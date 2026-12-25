
#include <SKSE/SKSE.h>
#include <SKSE/Logger.h>

#include <RE/Skyrim.h>
#include <RE/I/IVirtualMachine.h>
#include <RE/F/FunctionArguments.h>
#include <RE/P/PackUnpack.h>
#include <RE/I/IFunctionArguments.h>
#include <cstdint>
#include <memory>
#include <mutex>
#include <string>
#include <unordered_map>
#include <unordered_set>
#include <vector>
#include <sstream>
#include <charconv>
#include <algorithm>
#include <atomic>
#include <chrono>
#include <deque>
#include <optional>
#include <cmath>

#include <fstream>
#include <stdexcept>
#include <Windows.h>
#include <bcrypt.h>
#pragma comment(lib, "bcrypt.lib")


namespace
{
    struct PapyrusResult
    {
        bool completed = false;
        bool supported = false;
        std::string type = "None";
        std::int32_t intValue = 0;
        float floatValue = 0.0f;
        bool boolValue = false;
        std::string stringValue;
    };

    PapyrusResult g_lastResult;
    std::atomic_bool g_argumentCatalogueDataLoaded{false};

    // Shared argument catalogue snapshot.
    struct ArgumentCatalogueRecord
    {
        std::string displayName;
        std::string editorID;
        std::string pluginName;
        std::uint32_t localFormID = 0;
        RE::FormType formType = RE::FormType::None;
    };

    std::vector<ArgumentCatalogueRecord> g_argumentCatalogueRecords;
    std::vector<std::string> g_argumentCataloguePlugins;

    std::atomic_bool g_argumentCatalogueSnapshotReady{false};

    // Argus native logging categories.
    // All optional diagnostic categories default to OFF.
    std::atomic_bool g_argusLogCategories[9]{};

    bool ArgusLogEnabled(std::int32_t category)
    {
        if (category < 0 || category >= 9) return false;
        return g_argusLogCategories[category].load(
            std::memory_order_relaxed);
    }

    void NativeSetLogCategory(
        RE::StaticFunctionTag*,
        std::int32_t category,
        bool enabled)
    {
        if (category < 0 || category >= 9) return;

        g_argusLogCategories[category].store(
            enabled, std::memory_order_relaxed);
    }

    bool NativeIsLogCategoryEnabled(
        RE::StaticFunctionTag*,
        std::int32_t category)
    {
        return ArgusLogEnabled(category);
    }

    std::string ArgusSanitizeLogMessage(std::string message)
    {
        for (auto& ch : message) {
            if (ch == '\r' || ch == '\n') ch = ' ';
        }
        return message;
    }

    void NativeWriteArgusLog(
        RE::StaticFunctionTag*,
        std::int32_t category,
        std::string message)
    {
        if (!ArgusLogEnabled(category)) return;

        SKSE::log::info(
            "[ARGUS DIAG {}] {}",
            category,
            ArgusSanitizeLogMessage(message));
    }

    void NativeWriteArgusNotification(
        RE::StaticFunctionTag*,
        std::string message)
    {
        SKSE::log::info(
            "[ARGUS NOTIFICATION] {}",
            ArgusSanitizeLogMessage(message));
    }

    struct APIRequestRecord
    {
        std::mutex mutex;
        bool polling = false; // immutable once inserted into request map
        std::int32_t logRequestID = 0;
        bool completed = false;
        bool succeeded = false;
        bool supported = false;
        std::string expectedType = "None";
        std::string type = "None";
        std::int32_t intValue = 0;
        float floatValue = 0.0f;
        bool boolValue = false;
        std::string stringValue;
    };

    std::mutex g_requestMapMutex;
    std::unordered_map<std::int32_t, std::shared_ptr<APIRequestRecord>> g_requests;
    std::int32_t g_nextRequestID = 1;

    // Runtime session identity. Never persisted by the native bridge.
    const auto g_runtimeProcessStamp =
        std::chrono::system_clock::now().time_since_epoch().count();

    std::atomic<std::uint64_t> g_runtimeSessionGeneration{0};
    std::atomic_bool g_runtimeLoadInProgress{false};

    std::string BuildRuntimeSessionID()
    {
        return std::to_string(g_runtimeProcessStamp) + ":" +
            std::to_string(g_runtimeSessionGeneration.load());
    }

    // Rule action queue: protected by g_requestMapMutex, including session resets.
    // Only configured API actions are accepted; no engine calls under this lock.
    struct QueuedRuleAction
    {
        std::int32_t ticket;
        std::int32_t actionID;
        std::int32_t ruleID;
        bool recurring;
        std::uint64_t revision;
        bool dispatchCommitted = false;
    };

    constexpr std::size_t kRuleActionQueueCapacity = 32;
    std::deque<QueuedRuleAction> g_ruleActionQueue;
    std::optional<QueuedRuleAction> g_activeRuleAction;
    std::int64_t g_nextRuleActionTicket = 1;
    std::uint64_t g_ruleActionQueueRevision = 0;
    std::unordered_set<std::int32_t> g_ruleActionMutations;
    std::int64_t g_nextRuleActionMutationTicket = 1;
    bool g_ruleActionQueueFaulted = false;

    // Caller holds g_requestMapMutex. Queue only; normal input requests unaffected.
    bool RuleActionQueueBlocked()
    {
        return g_runtimeLoadInProgress.load() || g_ruleActionQueueFaulted ||
            !g_ruleActionMutations.empty();
    }

    // Caller holds g_requestMapMutex.
    std::string BuildRuleActionQueueToken()
    {
        return BuildRuntimeSessionID() + ":" +
            std::to_string(g_ruleActionQueueRevision);
    }

    // Caller holds g_requestMapMutex. This is the dispatch commitment point.
    // A later invalidation cannot cancel an already committed VM call.
    bool TryCommitQueuedRuleAction(const std::string& a_token, std::int32_t a_ticket)
    {
        if (RuleActionQueueBlocked() || a_token != BuildRuleActionQueueToken() ||
            !g_activeRuleAction || g_activeRuleAction->ticket != a_ticket ||
            g_activeRuleAction->revision != g_ruleActionQueueRevision ||
            g_activeRuleAction->dispatchCommitted) {
            return false;
        }
        g_activeRuleAction->dispatchCommitted = true;
        return true;
    }

    // Caller holds g_requestMapMutex. An executing action is not cancelled.
    void InvalidateQueuedRuleActions()
    {
        g_ruleActionQueue.clear();
        ++g_ruleActionQueueRevision;
    }

    void InvalidateRuntimeSession()
    {
        std::size_t discardedRequests = 0;
        {
            std::lock_guard<std::mutex> lock(g_requestMapMutex);

            discardedRequests = g_requests.size();
            g_requests.clear();
            InvalidateQueuedRuleActions();
            g_activeRuleAction.reset();
            g_ruleActionMutations.clear();
            g_ruleActionQueueFaulted = false;

            // Preserve the request counter within this process.
            g_runtimeSessionGeneration.fetch_add(1);
        }

        SKSE::log::info(
            "PSF Bridge: Runtime session changed. Session={}, DiscardedRequests={}",
            BuildRuntimeSessionID(),
            discardedRequests
        );
    }

    void OnPapyrusResult(
        RE::BSScript::Variable a_result,
        PapyrusResult& a_output)
    {
        a_output.completed = true;

        if (a_result.IsInt()) {
            a_output.supported = true;
            a_output.type = "Integer";
            a_output.intValue = a_result.GetSInt();
        }
        else if (a_result.IsFloat()) {
            a_output.supported = true;
            a_output.type = "Float";
            a_output.floatValue = a_result.GetFloat();
        }
        else if (a_result.IsBool()) {
            a_output.supported = true;
            a_output.type = "Boolean";
            a_output.boolValue = a_result.GetBool();
        }
        else if (a_result.IsString()) {
            a_output.supported = true;
            a_output.type = "String";
            a_output.stringValue = std::string(a_result.GetString());
        }
        else if (a_result.IsObject()) {
            a_output.type = "Object";
        }
        else if (a_result.IsArray()) {
            a_output.type = "Array";
        }

        SKSE::log::info(
            "PSF Bridge: Callback completed = {}, type = {}",
            a_output.completed,
            a_output.type
        );

        if (a_output.type == "Integer") {
            SKSE::log::info(
                "PSF Bridge: Captured integer = {}",
                a_output.intValue
            );
        }
    }

    struct RuntimeAPIArgument
    {
        enum class Type
        {
            Int,
            Float,
            Bool,
            String,
            Spell,
            Form,
            Perk,
            Faction,
            Actor,
            ObjectReference
        };

        Type type = Type::Int;
        std::int32_t intValue = 0;
        float floatValue = 0.0f;
        bool boolValue = false;
        std::string stringValue;
        std::string spellPlugin;
        std::uint32_t spellLocalFormID = 0;
        std::uint32_t referenceFormID = 0;
    };

    class RuntimeFunctionArguments final :
        public RE::BSScript::IFunctionArguments
    {
    public:
        explicit RuntimeFunctionArguments(
            std::vector<RuntimeAPIArgument> a_arguments) :
            _arguments(std::move(a_arguments))
        {
        }

        bool operator()(
            RE::BSScrapArray<RE::BSScript::Variable>& a_dst) const override
        {
            a_dst.resize(static_cast<std::uint32_t>(_arguments.size()));

            for (std::uint32_t i = 0; i < _arguments.size(); ++i) {
                auto& variable = a_dst[i];
                const auto& argument = _arguments[i];

                switch (argument.type) {
                case RuntimeAPIArgument::Type::Int:
                    variable.SetSInt(argument.intValue);
                    break;

                case RuntimeAPIArgument::Type::Float:
                    variable.SetFloat(argument.floatValue);
                    break;

                case RuntimeAPIArgument::Type::Bool:
                    variable.SetBool(argument.boolValue);
                    break;

                case RuntimeAPIArgument::Type::String:
                    variable.SetString(argument.stringValue);
                    break;

                case RuntimeAPIArgument::Type::Actor: {

                    RE::Actor* actor = nullptr;

                    if (argument.referenceFormID != 0) {

                        actor = RE::TESForm::LookupByID<RE::Actor>(
                            argument.referenceFormID);

                        if (!actor) {
                            SKSE::log::error(
                                "PSF Bridge: FormID {:08X} did not resolve to an Actor.",
                                argument.referenceFormID);
                            return false;
                        }
                    }

                    variable.Pack(actor);
                    break;
                }

                case RuntimeAPIArgument::Type::ObjectReference: {

                    RE::TESObjectREFR* reference = nullptr;

                    if (argument.referenceFormID != 0) {

                        reference = RE::TESForm::LookupByID<RE::TESObjectREFR>(
                            argument.referenceFormID);

                        if (!reference) {
                            SKSE::log::error(
                                "PSF Bridge: FormID {:08X} did not resolve to an ObjectReference.",
                                argument.referenceFormID);
                            return false;
                        }
                    }

                    variable.Pack(reference);
                    break;
                }

                case RuntimeAPIArgument::Type::Form: {
                    auto* handler = RE::TESDataHandler::GetSingleton();

                    if (!handler) {
                        return false;
                    }

                    auto* form = handler->LookupForm(
                        argument.spellLocalFormID,
                        argument.spellPlugin);

                    if (!form) {
                        SKSE::log::error(
                            "PSF Bridge: Could not resolve Form.");
                        return false;
                    }

                    variable.Pack(form);
                    break;
                }

                case RuntimeAPIArgument::Type::Perk: {
                    auto* handler = RE::TESDataHandler::GetSingleton();

                    if (!handler) {
                        return false;
                    }

                    auto* perk = handler->LookupForm<RE::BGSPerk>(
                        argument.spellLocalFormID,
                        argument.spellPlugin);

                    if (!perk) {
                        SKSE::log::error(
                            "PSF Bridge: Could not resolve Perk.");
                        return false;
                    }

                    variable.Pack(perk);
                    break;
                }

                case RuntimeAPIArgument::Type::Faction: {
                    auto* handler = RE::TESDataHandler::GetSingleton();

                    if (!handler) {
                        return false;
                    }

                    auto* faction = handler->LookupForm<RE::TESFaction>(
                        argument.spellLocalFormID,
                        argument.spellPlugin);

                    if (!faction) {
                        SKSE::log::error(
                            "PSF Bridge: Could not resolve Faction.");
                        return false;
                    }

                    variable.Pack(faction);
                    break;
                }

                case RuntimeAPIArgument::Type::Spell: {
                    auto* spell = RE::TESDataHandler::GetSingleton()
                        ->LookupForm<RE::SpellItem>(
                            argument.spellLocalFormID,
                            argument.spellPlugin);

                    if (!spell) {
                        SKSE::log::error(
                            "PSF Bridge: Could not resolve spell from plugin '{}'.",
                            argument.spellPlugin);
                        return false;
                    }

                    variable.Pack(spell);
                    break;
                }
                
                }
            }

            return true;
        }

    private:
        std::vector<RuntimeAPIArgument> _arguments;
    };

            struct GenericAPIRequest
            {
                bool isGlobal = false;
                std::string scriptName;
                std::string functionName;
                std::uint32_t targetFormID = 0;
                std::string expectedType;
                std::vector<RuntimeAPIArgument> arguments;
            };
    
            bool ParseGenericAPIRequest(
                const std::string& a_payload,
                GenericAPIRequest& a_request)
            {
                // Normalize ASCII protocol tokens without modifying argument data.
                const auto normalizeProtocolToken = [](std::string token) {
                    for (auto& ch : token) {
                        if (ch >= 'A' && ch <= 'Z') {
                            ch = static_cast<char>(ch - 'A' + 'a');
                        }
                    }
                    return token;
                };

                std::vector<std::string> fields;
                std::stringstream stream(a_payload);
                std::string field;
    
                while (std::getline(stream, field, '|')) {
                    fields.push_back(field);
                }
    
                if (fields.size() < 7 || fields[0] != "PSF1") {
                    SKSE::log::error("PSF Bridge: Invalid generic request header.");
                    return false;
                }
    
                if (fields[1] != "G" && fields[1] != "I") {
                    SKSE::log::error("PSF Bridge: Invalid generic request mode.");
                    return false;
                }
    
                a_request.isGlobal = fields[1] == "G";
                a_request.scriptName = fields[2];
                a_request.functionName = fields[3];
                a_request.expectedType = fields[5];
    
                if (a_request.scriptName.empty() || a_request.functionName.empty()) {
                    SKSE::log::error("PSF Bridge: Script and function names are required.");
                    return false;
                }
    
                std::uint32_t targetFormID = 0;
                const auto& targetText = fields[4];
    
                if (!targetText.empty()) {
                    const auto result = std::from_chars(
                        targetText.data(),
                        targetText.data() + targetText.size(),
                        targetFormID,
                        16);
    
                    if (result.ec != std::errc{} ||
                        result.ptr != targetText.data() + targetText.size()) {
                        SKSE::log::error("PSF Bridge: Invalid target FormID.");
                        return false;
                    }
                }
    
                a_request.targetFormID = targetFormID;
    
                if (a_request.isGlobal && targetFormID != 0) {
                    SKSE::log::error("PSF Bridge: Global requests must use target FormID 0.");
                    return false;
                }
    
                if (!a_request.isGlobal && targetFormID == 0) {
                    SKSE::log::error("PSF Bridge: Instance requests require a target FormID.");
                    return false;
                }
    
                const std::vector<std::string> supportedReturnTypes{
                    "None", "Int", "Float", "Bool", "String"
                };
    
                const auto normalizedReturnType =
                    normalizeProtocolToken(a_request.expectedType);

                for (const auto& supportedType : supportedReturnTypes) {
                    if (normalizeProtocolToken(supportedType) == normalizedReturnType) {
                        a_request.expectedType = supportedType;
                        break;
                    }
                }

                if (std::find(
                    supportedReturnTypes.begin(),
                    supportedReturnTypes.end(),
                    a_request.expectedType) == supportedReturnTypes.end()) {
                    SKSE::log::error("PSF Bridge: Unsupported expected return type.");
                    return false;
                }
    
                std::uint32_t argumentCount = 0;
                const auto& countText = fields[6];
    
                const auto countResult = std::from_chars(
                    countText.data(),
                    countText.data() + countText.size(),
                    argumentCount);
    
                if (countResult.ec != std::errc{} ||
                    countResult.ptr != countText.data() + countText.size() ||
                    argumentCount > 64 ||
                    fields.size() != 7 + argumentCount * 2) {
                    SKSE::log::error("PSF Bridge: Invalid argument count or payload length.");
                    return false;
                }
    
                for (std::uint32_t i = 0; i < argumentCount; ++i) {
                    const auto type = normalizeProtocolToken(fields[7 + i * 2]);
                    const auto& value = fields[8 + i * 2];
    
                    RuntimeAPIArgument argument;
    
                    if (type == "int") {
                        argument.type = RuntimeAPIArgument::Type::Int;
    
                        const auto result = std::from_chars(
                            value.data(), value.data() + value.size(),
                            argument.intValue);
    
                        if (result.ec != std::errc{} ||
                            result.ptr != value.data() + value.size()) {
                            SKSE::log::error("PSF Bridge: Invalid integer argument.");
                            return false;
                        }
                    }
                    else if (type == "float") {
                        argument.type = RuntimeAPIArgument::Type::Float;
    
                        try {
                            std::size_t parsed = 0;
                            argument.floatValue = std::stof(value, &parsed);
    
                            if (parsed != value.size()) {
                                return false;
                            }
                        }
                        catch (...) {
                            SKSE::log::error("PSF Bridge: Invalid float argument.");
                            return false;
                        }
                    }
                    else if (type == "bool") {
                        argument.type = RuntimeAPIArgument::Type::Bool;
    
                        if (normalizeProtocolToken(value) == "true" || value == "1") {
                            argument.boolValue = true;
                        }
                        else if (normalizeProtocolToken(value) == "false" || value == "0") {
                            argument.boolValue = false;
                        }
                        else {
                            SKSE::log::error("PSF Bridge: Invalid boolean argument.");
                            return false;
                        }
                    }
                    else if (type == "string") {
                        argument.type = RuntimeAPIArgument::Type::String;
                        argument.stringValue = value;
                    }
                    else if (type == "actor" || type == "objectreference") {

                        argument.type = type == "actor"
                            ? RuntimeAPIArgument::Type::Actor
                            : RuntimeAPIArgument::Type::ObjectReference;

                        const auto result = std::from_chars(
                            value.data(),
                            value.data() + value.size(),
                            argument.referenceFormID,
                            16);

                        if (result.ec != std::errc{} ||
                            result.ptr != value.data() + value.size()) {

                            SKSE::log::error(
                                "PSF Bridge: Invalid {} reference FormID.",
                                type);

                            return false;
                        }
                    }
                    else if (type == "spell" || type == "form" ||
                             type == "perk" || type == "faction") {

                        if (type == "spell") {
                            argument.type = RuntimeAPIArgument::Type::Spell;
                        } else if (type == "form") {
                            argument.type = RuntimeAPIArgument::Type::Form;
                        } else if (type == "perk") {
                            argument.type = RuntimeAPIArgument::Type::Perk;
                        } else {
                            argument.type = RuntimeAPIArgument::Type::Faction;
                        }

                        const auto separator = value.find(':');
                        if (separator == std::string::npos ||
                            separator == 0 ||
                            separator == value.size() - 1) {
                            SKSE::log::error("PSF Bridge: Invalid spell argument. Expected PluginName:LocalFormID.");
                            return false;
                        }

                        argument.spellPlugin = value.substr(0, separator);
                        const auto formIDText = value.substr(separator + 1);

                        const auto result = std::from_chars(
                            formIDText.data(),
                            formIDText.data() + formIDText.size(),
                            argument.spellLocalFormID,
                            16);

                        if (result.ec != std::errc{} ||
                            result.ptr != formIDText.data() + formIDText.size()) {
                            SKSE::log::error("PSF Bridge: Invalid spell local FormID.");
                            return false;
                        }
                    }
                    else {
                        SKSE::log::error(
                            "PSF Bridge: Unsupported argument type '{}'.", type);
                        return false;
                    }
    
                    a_request.arguments.push_back(std::move(argument));
                }
    
                return true;
            }


    class Callback final : public RE::BSScript::IStackCallbackFunctor
    {
    public:
        explicit Callback(PapyrusResult& a_output) :
            _output(a_output)
        {
        }

        void operator()(RE::BSScript::Variable a_result) override
        {
            SKSE::log::info("PSF Bridge: Callback invoked.");
            OnPapyrusResult(a_result, _output);
        }

        void SetObject(
            const RE::BSTSmartPointer<RE::BSScript::Object>&
        ) override
        {
        }

    private:
        PapyrusResult& _output;
    };

    class APIRequestCallback final : public RE::BSScript::IStackCallbackFunctor
    {
    public:
        explicit APIRequestCallback(std::shared_ptr<APIRequestRecord> a_request) :
            _request(std::move(a_request))
        {
        }

        void operator()(RE::BSScript::Variable a_result) override
        {
            if (!_request) {
                SKSE::log::error("PSF Bridge: Request callback has no request record.");
                return;
            }

            std::lock_guard<std::mutex> lock(_request->mutex);

            if (a_result.IsInt()) {
                _request->type = "Int";
                _request->intValue = a_result.GetSInt();
                _request->supported = true;
            }
            else if (a_result.IsFloat()) {
                _request->type = "Float";
                _request->floatValue = a_result.GetFloat();
                _request->supported = true;
            }
            else if (a_result.IsBool()) {
                _request->type = "Bool";
                _request->boolValue = a_result.GetBool();
                _request->supported = true;
            }
            else if (a_result.IsString()) {
                _request->type = "String";
                _request->stringValue = std::string(a_result.GetString());
                _request->supported = true;
            }
            else if (a_result.IsNoneObject()) {
                _request->type = "None";
                _request->supported = true;
            }
            else {
                _request->type = "Unsupported";
                _request->supported = false;
            }

            _request->succeeded = _request->supported && (_request->type == _request->expectedType);
            _request->completed = true;

            if (!_request->succeeded) {
                SKSE::log::warn(
                    "PSF Bridge: API callback unsuccessful; expected={}, received={}, supported={}",
                    _request->expectedType,
                    _request->type,
                    _request->supported);
            }

            if (ArgusLogEnabled(_request->polling ? 1 : 3)) {
                std::string value = "None";

                if (_request->type == "Int") {
                    value = std::to_string(_request->intValue);
                } else if (_request->type == "Float") {
                    value = std::to_string(_request->floatValue);
                } else if (_request->type == "Bool") {
                    value = _request->boolValue ? "True" : "False";
                } else if (_request->type == "String") {
                    value = ArgusSanitizeLogMessage(_request->stringValue);
                } else if (!_request->supported) {
                    value = "Unsupported";
                }

                SKSE::log::info(
                    "[ARGUS API RESULT] ID={} Polling={} Type={} Value={} Success={} Supported={}",
                    _request->logRequestID,
                    _request->polling,
                    _request->type,
                    value,
                    _request->succeeded,
                    _request->supported);
            }
        }

        void SetObject(
            const RE::BSTSmartPointer<RE::BSScript::Object>&
        ) override
        {
        }

    private:
        std::shared_ptr<APIRequestRecord> _request;
    };
    std::string CatalogueToLower(std::string value)
    {
        for (auto& character : value) {
            if (character >= 'A' && character <= 'Z') {
                character = static_cast<char>(
                    character - 'A' + 'a'
                );
            }
        }

        return value;
    }


    // PSF_NATIVE_API_INDEX_V1

    struct NativeAPIFunctionRecord
    {
        std::int32_t scriptIndex;
        std::int32_t functionIndex;
        std::string name;
        std::string searchName;
    };

    struct NativeAPIScriptRecord
    {
        std::string name;
        std::string searchName;
        std::string parent;
        std::int32_t functionCount = 0;
    };

    std::vector<NativeAPIScriptRecord> g_nativeAPIScripts;
    std::vector<NativeAPIFunctionRecord> g_nativeAPIFunctions;
    std::atomic_bool g_nativeAPIIndexReady{false};

    std::string NativeAPIFileSHA256(const std::string& path)
    {
        BCRYPT_ALG_HANDLE algorithm = nullptr;
        BCRYPT_HASH_HANDLE hash = nullptr;

        std::vector<unsigned char> object;

        struct Cleanup
        {
            BCRYPT_ALG_HANDLE& algorithm;
            BCRYPT_HASH_HANDLE& hash;

            ~Cleanup()
            {
                if (hash)
                    BCryptDestroyHash(hash);

                if (algorithm)
                    BCryptCloseAlgorithmProvider(algorithm, 0);
            }
        } cleanup{algorithm, hash};

        if (BCryptOpenAlgorithmProvider(
                &algorithm, BCRYPT_SHA256_ALGORITHM,
                nullptr, 0) < 0)
            throw std::runtime_error("SHA256 provider failed");

        DWORD objectSize = 0;
        DWORD returned = 0;

        if (BCryptGetProperty(
                algorithm, BCRYPT_OBJECT_LENGTH,
                reinterpret_cast<PUCHAR>(&objectSize),
                sizeof(objectSize), &returned, 0) < 0)
            throw std::runtime_error("SHA256 property failed");

        object.resize(objectSize);

        if (BCryptCreateHash(
                algorithm, &hash, object.data(),
                objectSize, nullptr, 0, 0) < 0)
            throw std::runtime_error("SHA256 creation failed");

        std::ifstream file(path, std::ios::binary);

        if (!file)
            throw std::runtime_error("Catalogue unavailable");

        std::vector<unsigned char> buffer(65536);

        while (file.read(
                   reinterpret_cast<char*>(buffer.data()),
                   buffer.size()) || file.gcount() > 0)
        {
            if (BCryptHashData(
                    hash, buffer.data(),
                    static_cast<ULONG>(file.gcount()), 0) < 0)
                throw std::runtime_error("SHA256 update failed");
        }

        if (!file.eof() || file.bad())
            throw std::runtime_error("Catalogue read failed");

        unsigned char digest[32]{};

        if (BCryptFinishHash(
                hash, digest, sizeof(digest), 0) < 0)
            throw std::runtime_error("SHA256 finish failed");

        // Destroy hash before its backing object is released.
        BCryptDestroyHash(hash);
        hash = nullptr;

        const char* hex = "0123456789abcdef";
        std::string result;

        for (auto byte : digest)
        {
            result += hex[byte >> 4];
            result += hex[byte & 15];
        }

        return result;
    }

    std::vector<std::string> NativeAPISplit(
        const std::string& line)
    {
        std::vector<std::string> fields;
        std::size_t start = 0;

        while (true)
        {
            auto end = line.find('\t', start);

            fields.push_back(line.substr(start, end - start));

            if (end == std::string::npos)
                break;

            start = end + 1;
        }

        return fields;
    }

    std::int32_t NativeAPIParseIndex(
        const std::string& value)
    {
        std::int32_t result = -1;

        const auto parsed = std::from_chars(
            value.data(),
            value.data() + value.size(),
            result);

        if (parsed.ec != std::errc{} ||
            parsed.ptr != value.data() + value.size() ||
            result < 0)
            throw std::runtime_error("Invalid index integer");

        return result;
    }

    bool LoadNativeAPISearchIndex()
    {
        if (g_nativeAPIIndexReady.load())
            return true;

        try
        {
            const std::string folder = "Data/PSF/API/";

            std::ifstream file(
                folder + "PSF_API_SearchIndex.tsv",
                std::ios::binary);

            if (!file)
                throw std::runtime_error("Search index missing");

            std::string line;

            if (!std::getline(file, line) ||
                line != "PSF_API_INDEX_V1")
                throw std::runtime_error("Invalid index version");

            if (!std::getline(file, line))
                throw std::runtime_error("Missing index header");

            const auto header = NativeAPISplit(line);

            if (header.size() != 4 || header[0] != "H")
                throw std::runtime_error("Invalid index header");

            const auto expectedScripts =
                NativeAPIParseIndex(header[2]);

            const auto expectedFunctions =
                NativeAPIParseIndex(header[3]);

            if (NativeAPIFileSHA256(
                    folder + "PSF_API_Catalogue.json")
                != header[1])
                throw std::runtime_error("Catalogue checksum mismatch");

            std::vector<NativeAPIScriptRecord> scripts;
            std::vector<NativeAPIFunctionRecord> functions;

            while (std::getline(file, line))
            {
                const auto fields = NativeAPISplit(line);

                if (fields.size() != 4)
                    throw std::runtime_error("Invalid record");

                const auto si = NativeAPIParseIndex(fields[1]);

                if (fields[0] == "S")
                {
                    if (si != static_cast<std::int32_t>(
                            scripts.size()) || fields[2].empty())
                        throw std::runtime_error("Invalid script index");

                    scripts.push_back({
                        fields[2],
                        CatalogueToLower(fields[2]),
                        fields[3],
                        0
                    });
                }
                else if (fields[0] == "F")
                {
                    if (scripts.empty() ||
                        si != static_cast<std::int32_t>(
                            scripts.size() - 1))
                        throw std::runtime_error("Invalid parent index");

                    const auto fi =
                        NativeAPIParseIndex(fields[2]);

                    auto& script = scripts.back();

                    if (fi != script.functionCount ||
                        fields[3].empty())
                        throw std::runtime_error("Invalid function index");

                    functions.push_back({
                        si,
                        fi,
                        fields[3],
                        CatalogueToLower(
                            script.name + "." + fields[3])
                    });

                    ++script.functionCount;
                }
                else
                {
                    throw std::runtime_error("Unknown record type");
                }
            }

            if (!file.eof() || file.bad() ||
                scripts.size() != static_cast<std::size_t>(
                    expectedScripts) ||
                functions.size() != static_cast<std::size_t>(
                    expectedFunctions))
                throw std::runtime_error("Index count mismatch");

            g_nativeAPIScripts = std::move(scripts);
            g_nativeAPIFunctions = std::move(functions);

            g_nativeAPIIndexReady.store(true);

            SKSE::log::info(
                "PSF API Index: Ready. Scripts={}, Functions={}",
                g_nativeAPIScripts.size(),
                g_nativeAPIFunctions.size());

            return true;
        }
        catch (const std::exception& error)
        {
            SKSE::log::error(
                "PSF API Index: {}", error.what());

            return false;
        }
    }

    std::string CatalogueFormatLocalFormID(
        std::uint32_t localFormID)
    {
        std::ostringstream stream;

        stream << std::uppercase
               << std::hex
               << localFormID;

        std::string result = stream.str();

        if (result.size() < 6) {
            result.insert(
                0,
                6 - result.size(),
                '0'
            );
        }

        return result;
    }

    bool CatalogueMatchesSearch(
        const ArgumentCatalogueRecord& record,
        const std::string& search)
    {
        if (search.empty()) {
            return true;
        }

        if (CatalogueToLower(record.displayName).find(search)
            != std::string::npos) {
            return true;
        }

        if (CatalogueToLower(record.editorID).find(search)
            != std::string::npos) {
            return true;
        }

        const auto formID = CatalogueToLower(
            CatalogueFormatLocalFormID(record.localFormID)
        );

        if (formID.find(search) != std::string::npos) {
            return true;
        }

        std::string hexSearch = search;

        if (hexSearch.rfind("0x", 0) == 0) {
            hexSearch.erase(0, 2);
        }

        if (!hexSearch.empty() && hexSearch.size() <= 8) {
            std::uint32_t parsedID = 0;

            const auto result = std::from_chars(
                hexSearch.data(),
                hexSearch.data() + hexSearch.size(),
                parsedID,
                16
            );

            if (result.ec == std::errc{} &&
                result.ptr == hexSearch.data() + hexSearch.size() &&
                parsedID == record.localFormID) {
                return true;
            }
        }

        return false;
    }


    struct ArgumentCatalogueSearchResult
    {
        std::vector<std::size_t> recordIndices;
        std::size_t totalMatches = 0;
    };

    ArgumentCatalogueSearchResult SearchArgumentCatalogue(
        const std::string& searchText,
        const std::string& pluginScope,
        RE::FormType formType)
    {
        ArgumentCatalogueSearchResult result;

        if (!g_argumentCatalogueSnapshotReady.load()) {
            return result;
        }

        constexpr std::size_t maxResults = 64;

        const auto search = CatalogueToLower(searchText);
        const auto plugin = CatalogueToLower(pluginScope);

        const bool allPlugins =
            plugin.empty() ||
            plugin == "all plugins";

        const bool allFormTypes =
            formType == RE::FormType::None;

        std::vector<std::size_t> matches;

        for (std::size_t i = 0;
             i < g_argumentCatalogueRecords.size();
             ++i) {

            const auto& record =
                g_argumentCatalogueRecords[i];

            if (!allFormTypes &&
                record.formType != formType) {
                continue;
            }

            if (!allPlugins &&
                CatalogueToLower(record.pluginName) != plugin) {
                continue;
            }

            if (!CatalogueMatchesSearch(record, search)) {
                continue;
            }

            matches.push_back(i);
        }

        result.totalMatches = matches.size();

        const auto compareRecords =
            [](std::size_t left, std::size_t right) {

            const auto& a =
                g_argumentCatalogueRecords[left];

            const auto& b =
                g_argumentCatalogueRecords[right];

            const auto nameA =
                CatalogueToLower(a.displayName);

            const auto nameB =
                CatalogueToLower(b.displayName);

            if (nameA != nameB) {
                return nameA < nameB;
            }

            const auto pluginA =
                CatalogueToLower(a.pluginName);

            const auto pluginB =
                CatalogueToLower(b.pluginName);

            if (pluginA != pluginB) {
                return pluginA < pluginB;
            }

            if (a.localFormID != b.localFormID) {
                return a.localFormID < b.localFormID;
            }

            return left < right;
        };

        const auto resultCount =
            (std::min)(maxResults, matches.size());

        std::partial_sort(
            matches.begin(),
            matches.begin() + resultCount,
            matches.end(),
            compareRecords
        );

        matches.resize(resultCount);

        result.recordIndices = std::move(matches);

        return result;
    }




    bool BuildArgumentCataloguePluginSnapshot()
    {
        auto* handler = RE::TESDataHandler::GetSingleton();

        if (!handler) {
            SKSE::log::error("PSF Catalogue: Data handler unavailable.");
            return false;
        }

        const auto standardCount = handler->GetLoadedModCount();
        const auto lightCount = handler->GetLoadedLightModCount();

        auto standardFiles = handler->GetLoadedMods();
        auto lightFiles = handler->GetLoadedLightMods();

        if (standardCount == 0 ||
            !standardFiles ||
            (lightCount > 0 && !lightFiles)) {
            SKSE::log::error("PSF Catalogue: Plugin arrays unavailable.");
            return false;
        }

        std::vector<std::string> plugins;

        plugins.reserve(
            static_cast<std::size_t>(standardCount) +
            static_cast<std::size_t>(lightCount)
        );

        auto appendPlugin = [&plugins](const RE::TESFile* file) {
            if (!file) {
                return false;
            }

            std::string name(file->GetFilename());

            if (name.empty()) {
                return false;
            }

            plugins.push_back(std::move(name));
            return true;
        };

        for (std::size_t i = 0; i < standardCount; ++i) {
            if (!appendPlugin(standardFiles[i])) {
                SKSE::log::error("PSF Catalogue: Invalid standard plugin entry.");
                return false;
            }
        }

        for (std::size_t i = 0; i < lightCount; ++i) {
            if (!appendPlugin(lightFiles[i])) {
                SKSE::log::error("PSF Catalogue: Invalid light plugin entry.");
                return false;
            }
        }

        g_argumentCataloguePlugins.swap(plugins);

        SKSE::log::info(
            "PSF Catalogue: Plugin snapshot built. Standard={}, Light={}, Total={}",
            standardCount,
            lightCount,
            g_argumentCataloguePlugins.size()
        );

        return true;
    }


    void CollectArgumentCatalogueForms(
        RE::TESDataHandler* handler,
        RE::FormType formType,
        std::vector<ArgumentCatalogueRecord>& records)
    {
        if (!handler) {
            return;
        }

        const auto& forms = handler->GetFormArray(formType);

        std::size_t accepted = 0;
        std::size_t rejected = 0;

        for (auto* form : forms) {
            if (!form ||
                form->IsDeleted() ||
                form->IsDynamicForm() ||
                form->GetFormType() != formType) {
                ++rejected;
                continue;
            }

            const auto* file = form->GetFile(0);

            if (!file) {
                ++rejected;
                continue;
            }

            std::string pluginName(file->GetFilename());

            if (pluginName.empty()) {
                ++rejected;
                continue;
            }

            const auto localFormID = form->GetLocalFormID();

            if (localFormID == 0 ||
                localFormID > 0x00FFFFFF) {
                ++rejected;
                continue;
            }

            auto* resolvedForm =
                handler->LookupForm(localFormID, pluginName);

            if (resolvedForm != form) {
                ++rejected;
                continue;
            }

            ArgumentCatalogueRecord record;

            record.pluginName = pluginName;
            record.localFormID = localFormID;
            record.formType = formType;

            const char* name = form->GetName();
            const char* editorID = form->GetFormEditorID();

            if (name && name[0] != '\0') {
                record.displayName = name;
            }

            if (editorID && editorID[0] != '\0') {
                record.editorID = editorID;
            }

            if (record.displayName.empty()) {
                record.displayName = record.editorID;
            }

            if (record.displayName.empty()) {
                std::ostringstream fallback;

                fallback << pluginName
                         << ":"
                         << std::uppercase
                         << std::hex
                         << localFormID;

                record.displayName = fallback.str();
            }

            records.push_back(std::move(record));
            ++accepted;
        }

        SKSE::log::info(
            "PSF Catalogue: FormType={}, Accepted={}, Rejected={}",
            static_cast<std::uint32_t>(formType),
            accepted,
            rejected
        );
    }


    bool BuildArgumentCatalogueFormSnapshot()
    {
        auto* handler = RE::TESDataHandler::GetSingleton();

        if (!handler) {
            SKSE::log::error(
                "PSF Catalogue: Cannot build form snapshot."
            );
            return false;
        }

        const RE::FormType supportedTypes[] = {
            RE::FormType::Spell,
            RE::FormType::Perk,
            RE::FormType::Faction,
            RE::FormType::Weapon,
            RE::FormType::Armor,
            RE::FormType::AlchemyItem,
            RE::FormType::Ingredient,
            RE::FormType::Book,
            RE::FormType::Misc,
            RE::FormType::Ammo,
            RE::FormType::Keyword,
            RE::FormType::NPC,
            RE::FormType::KeyMaster,
            RE::FormType::Enchantment,
            RE::FormType::Race,
            RE::FormType::FormList
        };

        std::vector<ArgumentCatalogueRecord> records;

        for (const auto formType : supportedTypes) {
            CollectArgumentCatalogueForms(
                handler,
                formType,
                records
            );
        }

        if (records.empty()) {
            SKSE::log::error(
                "PSF Catalogue: Form snapshot is empty."
            );
            return false;
        }

        g_argumentCatalogueRecords.swap(records);

        SKSE::log::info(
            "PSF Catalogue: Form snapshot built. Total records={}",
            g_argumentCatalogueRecords.size()
        );

        return true;
    }


    void OnSKSEMessage(SKSE::MessagingInterface::Message* a_message)
    {

        if (a_message &&
            a_message->type == SKSE::MessagingInterface::kDataLoaded) {

            LoadNativeAPISearchIndex();

            g_argumentCatalogueDataLoaded.store(true);

            if (!g_argumentCatalogueSnapshotReady.load()) {

                bool snapshotBuilt = false;

                try {
                    SKSE::log::info(
                        "PSF Catalogue: Building shared snapshot."
                    );

                    const bool pluginsReady =
                        BuildArgumentCataloguePluginSnapshot();

                    snapshotBuilt =
                        pluginsReady &&
                        BuildArgumentCatalogueFormSnapshot();

                } catch (...) {

                    snapshotBuilt = false;

                    g_argumentCataloguePlugins.clear();
                    g_argumentCatalogueRecords.clear();

                    SKSE::log::error(
                        "PSF Catalogue: Exception during snapshot construction."
                    );
                }

                if (snapshotBuilt) {

                    g_argumentCatalogueSnapshotReady.store(true);

                    SKSE::log::info(
                        "PSF Catalogue: Shared snapshot ready."
                    );

                } else {

                    g_argumentCataloguePlugins.clear();
                    g_argumentCatalogueRecords.clear();

                    SKSE::log::error(
                        "PSF Catalogue: Shared snapshot failed."
                    );
                }
            }

            SKSE::log::info(
                "PSF Catalogue: Skyrim data loaded."
            );

            return;
        }

        if (!a_message) {
            return;
        }

        if (a_message->type == SKSE::MessagingInterface::kPreLoadGame) {
            {
                std::lock_guard<std::mutex> lock(g_requestMapMutex);
                g_runtimeLoadInProgress.store(true);
                InvalidateQueuedRuleActions();
            }
            SKSE::log::info("PSF Bridge: Game load transition started.");
            return;
        }

        if (a_message->type == SKSE::MessagingInterface::kNewGame) {
            g_runtimeLoadInProgress.store(true);
            InvalidateRuntimeSession();
            g_runtimeLoadInProgress.store(false);
            return;
        }

        if (a_message->type != SKSE::MessagingInterface::kPostLoadGame) {
            return;
        }

        if (!a_message->data) {
            g_runtimeLoadInProgress.store(false);
            SKSE::log::warn("PSF Bridge: Game load unsuccessful.");
            return;
        }

        g_runtimeLoadInProgress.store(true);
        InvalidateRuntimeSession();
        g_runtimeLoadInProgress.store(false);

        SKSE::log::info("PSF Bridge: kPostLoadGame received.");

        auto* vm =
            RE::BSScript::Internal::VirtualMachine::GetSingleton();

        if (!vm) {
            SKSE::log::error("PSF Bridge: Papyrus VM not available.");
            return;
        }

        auto* player = RE::PlayerCharacter::GetSingleton();

        if (!player) {
            SKSE::log::error("PSF Bridge: PlayerCharacter not available.");
            return;
        }

        auto* handlePolicy = vm->GetObjectHandlePolicy();

        if (!handlePolicy) {
            SKSE::log::error(
                "PSF Bridge: Object handle policy not available."
            );
            return;
        }

        const auto playerHandle =
            handlePolicy->GetHandleForObject(
                RE::PlayerCharacter::FORMTYPE,
                player
            );

        SKSE::log::info(
            "PSF Bridge: handle is ActorCharacter type = {}",
            handlePolicy->HandleIsType(
                static_cast<RE::VMTypeID>(RE::FormType::ActorCharacter),
                playerHandle
            )
        );

        if (playerHandle == handlePolicy->EmptyHandle()) {
            SKSE::log::error(
                "PSF Bridge: Could not obtain player VM handle."
            );
            return;
        }

        const bool handleAvailable =
            handlePolicy->IsHandleObjectAvailable(playerHandle);

        auto* resolvedForm =
            handlePolicy->GetObjectForHandle(
                RE::PlayerCharacter::FORMTYPE,
                playerHandle
            );

        SKSE::log::info(
            "PSF Bridge: Handle available = {}, resolves to player = {}",
            handleAvailable,
            resolvedForm == player
        );

        RE::BSTSmartPointer<RE::BSScript::ObjectTypeInfo> actorTypeInfo;
        const bool actorTypeFound =
            vm->GetScriptObjectType(
                RE::BSFixedString("Actor"),
                actorTypeInfo
            );

        RE::BSTSmartPointer<RE::BSScript::ObjectTypeInfo> playerTypeInfo;
        const bool playerTypeFound =
            vm->GetScriptObjectType(
                RE::BSFixedString("PlayerCharacter"),
                playerTypeInfo
            );

        SKSE::log::info(
            "PSF Bridge: Papyrus type Actor = {}, PlayerCharacter = {}",
            actorTypeFound,
            playerTypeFound
        );

        if (actorTypeInfo) {
            const auto functionCount = actorTypeInfo->GetNumMemberFuncs();
            const auto* functions = actorTypeInfo->GetMemberFuncIter();

            SKSE::log::info(
                "PSF Bridge: Actor member function count = {}",
                functionCount
            );

            for (std::uint32_t i = 0; i < functionCount; ++i) {
                if (functions[i].func &&
                    functions[i].func->GetName() ==
                    RE::BSFixedString("GetLevel")) {
                    SKSE::log::info(
                        "PSF Bridge: Actor.GetLevel found in function table; native = {}, static = {}, parameters = {}",
                        functions[i].func->GetIsNative(),
                        functions[i].func->GetIsStatic(),
                        functions[i].func->GetParamCount()
                    );
                }
            }
        }

        RE::VMTypeID actorTypeID{};
        const bool actorTypeIDFound =
            vm->GetTypeIDForScriptObject(
                RE::BSFixedString("Actor"),
                actorTypeID
            );

        SKSE::log::info(
            "PSF Bridge: Actor type ID found = {}, type ID = {}",
            actorTypeIDFound,
            static_cast<std::uint32_t>(actorTypeID)
        );

        RE::BSTSmartPointer<RE::BSScript::Object> actorObject;

        const bool foundActorObject =
            vm->FindBoundObject(
                playerHandle,
                "Actor",
                actorObject
            );

        if (!foundActorObject || !actorObject) {
            if (vm->CreateObject(
                RE::BSFixedString("Actor"),
                actorObject
            ) && actorObject) {
                RE::BSScript::BindID(
                    actorObject,
                    player,
                    static_cast<RE::VMTypeID>(
                        RE::FormType::ActorCharacter
                        )
                );

                SKSE::log::info(
                    "PSF Bridge: Created and bound Actor Papyrus object = {}",
                    static_cast<bool>(actorObject)
                );
            }
        }

        if (actorObject) {
            const auto* typeInfo = actorObject->GetTypeInfo();

            SKSE::log::info(
                "PSF Bridge: Found Papyrus object type = {}",
                typeInfo ? typeInfo->GetName() : "<no type info>"
            );
        }
        else {
            SKSE::log::info(
                "PSF Bridge: No Papyrus object returned by FindBoundObject."
            );
        }

        SKSE::log::info(
            "PSF Bridge: FindBoundObject(PlayerCharacter) = {}, object = {}",
            foundActorObject,
            static_cast<bool>(actorObject)
        );

        if (!actorObject) {
            SKSE::log::error(
                "PSF Bridge: No bound Actor object for instance call."
            );
            return;
        }

        RE::BSTSmartPointer<RE::BSScript::IStackCallbackFunctor> callback;

        g_lastResult = PapyrusResult{};
        callback.reset(new Callback(g_lastResult));

        auto* arguments = RE::MakeFunctionArguments();

        const bool dispatched = vm->DispatchMethodCall(
            actorObject,
            RE::BSFixedString("GetLevel"),
            arguments,
            callback
        );

        if (!dispatched) {
            SKSE::log::error(
                "PSF Bridge: Actor.GetLevel() instance dispatch failed."
            );
            return;
        }

        SKSE::log::info(
            "PSF Bridge: Actor.GetLevel() instance dispatch accepted."
        );
    }
}
std::int32_t BeginAPIRequest(RE::StaticFunctionTag*, std::int32_t a_definitionID, std::string a_parameter)
{
    const auto requestSessionGeneration =
        g_runtimeSessionGeneration.load();

    if (g_runtimeLoadInProgress.load()) {
        return 0;
    }


    if (a_definitionID < 0 || a_definitionID > 2) {
        SKSE::log::error("PSF Bridge: Unsupported API definition ID = {}", a_definitionID);
        return 0;
    }
    std::string expectedType;
    if (a_definitionID == 0) {
        expectedType = "Float";
        if (a_parameter.empty()) {
            SKSE::log::error("PSF Bridge: Actor.GetActorValue requires a parameter.");
            return 0;
        }
    }
    else if (a_definitionID == 1) {
        expectedType = "Int";
    }
    else {
        expectedType = "Bool";
    }

    auto* vm = RE::BSScript::Internal::VirtualMachine::GetSingleton();
    auto* player = RE::PlayerCharacter::GetSingleton();
    if (!vm || !player) {
        SKSE::log::error("PSF Bridge: VM or player unavailable for API request.");
        return 0;
    }

    auto* handlePolicy = vm->GetObjectHandlePolicy();
    if (!handlePolicy) {
        SKSE::log::error("PSF Bridge: Object handle policy unavailable.");
        return 0;
    }

    const auto playerHandle = handlePolicy->GetHandleForObject(
        RE::PlayerCharacter::FORMTYPE, player);
    if (playerHandle == handlePolicy->EmptyHandle()) {
        SKSE::log::error("PSF Bridge: Could not obtain player VM handle.");
        return 0;
    }

    RE::BSTSmartPointer<RE::BSScript::Object> actorObject;
    if (!vm->FindBoundObject(playerHandle, "Actor", actorObject) || !actorObject) {
        if (!vm->CreateObject(RE::BSFixedString("Actor"), actorObject) || !actorObject) {
            SKSE::log::error("PSF Bridge: Could not create Actor Papyrus object.");
            return 0;
        }
        RE::BSScript::BindID(
            actorObject, player,
            static_cast<RE::VMTypeID>(RE::FormType::ActorCharacter));
    }

    auto request = std::make_shared<APIRequestRecord>();
    request->expectedType = expectedType;

    std::int32_t requestID = 0;
    {
        std::lock_guard<std::mutex> lock(g_requestMapMutex);
        if (g_runtimeLoadInProgress.load() ||
            g_runtimeSessionGeneration.load() != requestSessionGeneration) {
            return 0;
        }

        if (g_nextRequestID <= 0) {
            SKSE::log::error("PSF Bridge: Request ID space exhausted.");
            return 0;
        }
        requestID = g_nextRequestID++;
        request->logRequestID = requestID;
        g_requests.emplace(requestID, request);
    }

    RE::BSTSmartPointer<RE::BSScript::IStackCallbackFunctor> callback;
    callback.reset(new APIRequestCallback(request));

    if (g_runtimeLoadInProgress.load() ||
        g_runtimeSessionGeneration.load() != requestSessionGeneration) {

        {
            std::lock_guard<std::mutex> lock(g_requestMapMutex);
            g_requests.erase(requestID);
        }

        SKSE::log::info(
            "PSF Bridge: Request discarded before dispatch; ID = {}",
            requestID);

        return 0;
    }

    RE::BSFixedString functionName;
    RE::BSScript::IFunctionArguments* arguments = nullptr;

    if (a_definitionID == 0) {
        functionName = RE::BSFixedString("GetActorValue");
        arguments = RE::MakeFunctionArguments(RE::BSFixedString(a_parameter));
    }
    else if (a_definitionID == 1) {
        functionName = RE::BSFixedString("GetSpellCount");
        arguments = RE::MakeFunctionArguments();
    }
    else {
        functionName = RE::BSFixedString("IsWeaponDrawn");
        arguments = RE::MakeFunctionArguments();
    }

    const bool dispatched = vm->DispatchMethodCall(
        actorObject, functionName, arguments, callback);

    if (!dispatched) {
        {
            std::lock_guard<std::mutex> lock(g_requestMapMutex);
            g_requests.erase(requestID);
        }
        SKSE::log::error(
            "PSF Bridge: Dispatch failed for API definition ID = {}",
            a_definitionID);
        return 0;
    }

    SKSE::log::info(
        "PSF Bridge: API request {} dispatched for definition {}",
        requestID, a_definitionID);
    return requestID;
}

// Poll-only parsed descriptor cache. Exact payload keys include all dynamic IDs.
// No VM objects or resolved form pointers are retained.
static bool GetPollingDescriptor(const std::string& payload,
    const std::string& session, GenericAPIRequest& result)
{
    static std::mutex mutex;
    static std::string cachedSession;
    static std::unordered_map<std::string, GenericAPIRequest> cache;
    constexpr std::size_t maxDescriptors = 256;
    std::lock_guard<std::mutex> lock(mutex);
    if (g_runtimeLoadInProgress.load() || session != BuildRuntimeSessionID()) return false;
    if (cachedSession != session) {
        cache.clear();
        cachedSession = session;
    }
    const auto it = cache.find(payload);
    if (it != cache.end()) {
        result = it->second;
        return true;
    }
    if (!ParseGenericAPIRequest(payload, result)) return false;
    // Bound memory even when dynamic target IDs change frequently.
    if (payload.size() <= 16384) {
        if (cache.size() >= maxDescriptors) cache.clear();
        cache.emplace(payload, result);
    }
    return true;
}

static std::int32_t BeginGenericAPIRequestCore(
    std::string a_payload, const std::string& a_token, std::int32_t a_ticket,
    const std::string& a_pollSession = "")
{
    const auto requestSessionGeneration =
        g_runtimeSessionGeneration.load();

    if (g_runtimeLoadInProgress.load()) {
        return 0;
    }


    if (!a_pollSession.empty() && a_pollSession != BuildRuntimeSessionID()) return 0;

    GenericAPIRequest parsedRequest;

    if (!(a_pollSession.empty()
        ? ParseGenericAPIRequest(a_payload, parsedRequest)
        : GetPollingDescriptor(a_payload, a_pollSession, parsedRequest))) {
        return 0;
    }

    auto* vm = RE::BSScript::Internal::VirtualMachine::GetSingleton();
    if (!vm) {
        SKSE::log::error("PSF Bridge: VM unavailable for generic request.");
        return 0;
    }

    RE::BSTSmartPointer<RE::BSScript::Object> instanceObject;

    if (!parsedRequest.isGlobal) {

        RE::TESForm* targetForm = nullptr;
        RE::VMTypeID targetVMType{};

        std::string normalizedInstanceScript = parsedRequest.scriptName;

        for (char& character : normalizedInstanceScript) {
            if (character >= 'A' && character <= 'Z') {
                character = static_cast<char>(character - 'A' + 'a');
            }
        }

        if (normalizedInstanceScript == "actor") {
            parsedRequest.scriptName = "Actor";
        } else if (normalizedInstanceScript == "spell") {
            parsedRequest.scriptName = "Spell";
        } else if (normalizedInstanceScript == "objectreference") {
            parsedRequest.scriptName = "ObjectReference";
        }

        if (parsedRequest.scriptName == "Actor") {

            targetForm = RE::TESForm::LookupByID<RE::Actor>(
                parsedRequest.targetFormID);

            targetVMType = static_cast<RE::VMTypeID>(
                RE::FormType::ActorCharacter);

        } else if (parsedRequest.scriptName == "Spell") {

            targetForm = RE::TESForm::LookupByID<RE::SpellItem>(
                parsedRequest.targetFormID);

            targetVMType = static_cast<RE::VMTypeID>(
                RE::FormType::Spell);

        } else if (parsedRequest.scriptName == "ObjectReference") {

            targetForm = RE::TESForm::LookupByID<RE::TESObjectREFR>(
                parsedRequest.targetFormID);

            targetVMType = static_cast<RE::VMTypeID>(
                RE::FormType::Reference);

        } else {

            SKSE::log::error(
                "PSF Bridge: Unsupported instance type '{}'.",
                parsedRequest.scriptName);

            return 0;
        }

        if (!targetForm) {

            SKSE::log::error(
                "PSF Bridge: FormID {:08X} did not resolve to {}.",
                parsedRequest.targetFormID,
                parsedRequest.scriptName);

            return 0;
        }

        auto* handlePolicy = vm->GetObjectHandlePolicy();

        if (!handlePolicy) {
            SKSE::log::error(
                "PSF Bridge: Object handle policy unavailable.");
            return 0;
        }

        const auto targetHandle = handlePolicy->GetHandleForObject(
            targetVMType, targetForm);

        if (targetHandle == handlePolicy->EmptyHandle()) {

            SKSE::log::error(
                "PSF Bridge: Could not obtain target {} VM handle.",
                parsedRequest.scriptName);

            return 0;
        }

        if (!vm->FindBoundObject(
                targetHandle,
                parsedRequest.scriptName.c_str(),
                instanceObject) ||
            !instanceObject) {

            if (!vm->CreateObject(
                    RE::BSFixedString(parsedRequest.scriptName),
                    instanceObject) ||
                !instanceObject) {

                SKSE::log::error(
                    "PSF Bridge: Could not create target {} Papyrus object.",
                    parsedRequest.scriptName);

                return 0;
            }

            RE::BSScript::BindID(
                instanceObject,
                targetForm,
                targetVMType);
        }
    }

    std::vector<RuntimeAPIArgument> arguments =
        std::move(parsedRequest.arguments);

    auto request = std::make_shared<APIRequestRecord>();
    request->expectedType = parsedRequest.expectedType;
    request->polling = !a_pollSession.empty();

    std::int32_t requestID = 0;
    {
        std::lock_guard<std::mutex> lock(g_requestMapMutex);

        if (g_runtimeLoadInProgress.load() ||
            g_runtimeSessionGeneration.load() != requestSessionGeneration) {
            return 0;
        }

        if (g_nextRequestID <= 0) {
            SKSE::log::error("PSF Bridge: Request ID space exhausted.");
            return 0;
        }

        if (request->polling) {
            const auto pollingCount = std::count_if(g_requests.begin(), g_requests.end(),
                [](const auto& item) { return item.second->polling; });
            if (pollingCount >= 32) return 0;
        }
        requestID = g_nextRequestID++;
        request->logRequestID = requestID;
        g_requests.emplace(requestID, request);
    }

    RE::BSTSmartPointer<RE::BSScript::IStackCallbackFunctor> callback;
    callback.reset(new APIRequestCallback(request));

    bool canDispatch = false;
    {
        std::lock_guard<std::mutex> lock(g_requestMapMutex);
        canDispatch = !g_runtimeLoadInProgress.load() &&
            g_runtimeSessionGeneration.load() == requestSessionGeneration;
        if (canDispatch && a_ticket > 0) {
            canDispatch = TryCommitQueuedRuleAction(a_token, a_ticket);
        }
        if (!canDispatch) {
            g_requests.erase(requestID);
        }
    }
    if (!canDispatch) {
        SKSE::log::info(
            "PSF Bridge: Request discarded before dispatch; ID = {}, ticket = {}",
            requestID, a_ticket);
        return 0;
    }

    auto* packedArguments =
        new RuntimeFunctionArguments(std::move(arguments));

    bool dispatched = false;

    if (parsedRequest.isGlobal) {
        dispatched = vm->DispatchStaticCall(
            RE::BSFixedString(parsedRequest.scriptName),
            RE::BSFixedString(parsedRequest.functionName),
            packedArguments,
            callback);
    } else {
        dispatched = vm->DispatchMethodCall(
            instanceObject,
            RE::BSFixedString(parsedRequest.functionName),
            packedArguments,
            callback);
    }

    if (!dispatched) {
        {
            std::lock_guard<std::mutex> lock(g_requestMapMutex);
            g_requests.erase(requestID);
        }

        SKSE::log::error(
            "PSF Bridge: Generic {} dispatch failed for {}.{}",
            parsedRequest.isGlobal ? "global" : "instance",
            parsedRequest.scriptName,
            parsedRequest.functionName);
        return 0;
    }

    if (ArgusLogEnabled(request->polling ? 0 : 2)) {
        SKSE::log::info(
            "[ARGUS API REQUEST] ID={} Polling={} Ticket={} Mode={} Function={}.{} Payload={}",
            requestID,
            request->polling,
            a_ticket,
            parsedRequest.isGlobal ? "Global" : "Instance",
            parsedRequest.scriptName,
            parsedRequest.functionName,
            ArgusSanitizeLogMessage(a_payload));
    }

    return requestID;
}
// 145.4: select only due entries, with bounded priority advantage.
// A low priority entry overdue by >2 seconds outranks a newly due high entry.
static std::vector<std::int32_t> ChoosePollingSlots(
    const std::vector<std::int32_t>& entries, const std::vector<float>& due,
    const std::vector<std::int32_t>& priorities, const std::vector<std::int32_t>& pending,
    float now, std::int32_t capacity)
{
    std::vector<std::int32_t> result(32, 0);
    if (entries.size() != due.size() || entries.size() != priorities.size() ||
        entries.size() > 100 || pending.size() > 32 || capacity < 1 || capacity > 32 ||
        !std::isfinite(now)) return result;
    std::unordered_set<std::int32_t> busy;
    std::int32_t outstanding = 0;
    for (auto id : pending) if (id > 0) { busy.insert(id); ++outstanding; }
    const auto available = (std::max)(0, capacity - outstanding);
    struct Candidate { std::size_t slot; double score; float deadline; };
    std::vector<Candidate> candidates;
    std::unordered_set<std::int32_t> seen;
    for (std::size_t i = 0; i < entries.size(); ++i) {
        if (entries[i] <= 0 || busy.count(entries[i]) || !std::isfinite(due[i]) ||
            due[i] > now || !seen.insert(entries[i]).second) continue;
        const auto priority = std::clamp(priorities[i], 0, 2);
        candidates.push_back({i, static_cast<double>(now) - due[i] + priority, due[i]});
    }
    std::sort(candidates.begin(), candidates.end(), [](const Candidate& a, const Candidate& b) {
        if (a.score != b.score) return a.score > b.score;
        if (a.deadline != b.deadline) return a.deadline < b.deadline;
        return a.slot < b.slot;
    });
    const auto count = (std::min)(candidates.size(), static_cast<std::size_t>(available));
    for (std::size_t i = 0; i < count; ++i)
        result[i] = static_cast<std::int32_t>(candidates[i].slot + 1);
    return result;
}

std::vector<std::int32_t> SelectPollingSlots(RE::StaticFunctionTag*,
    std::vector<std::int32_t> entries, std::vector<float> due,
    std::vector<std::int32_t> priorities, std::vector<std::int32_t> pending,
    float now, std::int32_t capacity, std::string session)
{
    if (session.empty() || g_runtimeLoadInProgress.load() || session != BuildRuntimeSessionID())
        return std::vector<std::int32_t>(32, 0);
    return ChoosePollingSlots(entries, due, priorities, pending, now, capacity);
}

// 145.3B.1: bounded submission, no waiting for VM callbacks.
// Each returned slot corresponds to the input slot; zero means not dispatched.
std::vector<std::int32_t> BeginPollingBatch(RE::StaticFunctionTag*,
    std::vector<std::string> a_payloads, std::string a_session)
{
    // Preserve the legacy eight-slot shape; accept expanded callers up to 32.
    std::vector<std::int32_t> ids(a_payloads.size() > 8 ? 32 : 8, 0);
    if (a_payloads.size() > ids.size() || a_session.empty()) return ids;
    for (std::size_t i = 0; i < a_payloads.size(); ++i) {
        if (g_runtimeLoadInProgress.load() || a_session != BuildRuntimeSessionID()) break;
        if (!a_payloads[i].empty()) {
            ids[i] = BeginGenericAPIRequestCore(std::move(a_payloads[i]), "", 0, a_session);
        }
    }
    return ids;
}

// Fixed shape: -1 missing/stale, 0 pending, 1 success, 2 failure.
std::vector<std::int32_t> GetPollingBatchStatus(RE::StaticFunctionTag*,
    std::vector<std::int32_t> a_ids, std::string a_session)
{
    std::vector<std::int32_t> status(a_ids.size() > 8 ? 32 : 8, -1);
    if (a_ids.size() > status.size() || a_session.empty()) return status;
    std::lock_guard<std::mutex> mapLock(g_requestMapMutex);
    if (g_runtimeLoadInProgress.load() || a_session != BuildRuntimeSessionID()) return status;
    for (std::size_t i = 0; i < a_ids.size(); ++i) {
        const auto it = g_requests.find(a_ids[i]);
        if (it == g_requests.end()) continue;
        std::lock_guard<std::mutex> requestLock(it->second->mutex);
        status[i] = !it->second->completed ? 0 : (it->second->succeeded ? 1 : 2);
    }
    return status;
}

std::int32_t BeginGenericAPIRequest(RE::StaticFunctionTag*, std::string a_payload)
{
    // Unified generic dispatch with optional queue credentials.
    if (a_payload.rfind("PSFQ1|", 0) == 0) {
        const auto tokenEnd = a_payload.find('|', 6);

        if (tokenEnd == std::string::npos || tokenEnd == 6)
            return 0;

        const auto ticketEnd = a_payload.find('|', tokenEnd + 1);

        if (ticketEnd == std::string::npos)
            return 0;

        const auto token = a_payload.substr(6, tokenEnd - 6);
        const auto ticketText = a_payload.substr(
            tokenEnd + 1, ticketEnd - tokenEnd - 1);

        std::int32_t ticket = 0;

        const auto parsed = std::from_chars(
            ticketText.data(),
            ticketText.data() + ticketText.size(),
            ticket);

        if (parsed.ec != std::errc{} ||
            parsed.ptr != ticketText.data() + ticketText.size() ||
            ticket <= 0)
            return 0;

        auto payload = a_payload.substr(ticketEnd + 1);

        if (payload.rfind("PSF1|", 0) != 0)
            return 0;

        return BeginGenericAPIRequestCore(
            std::move(payload), token, ticket);
    }

    return BeginGenericAPIRequestCore(std::move(a_payload), "", 0);
}

std::int32_t BeginQueuedGenericAPIRequest(RE::StaticFunctionTag*, std::string a_payload,
    std::string a_token, std::int32_t a_ticket)
{
    if (a_ticket <= 0 || a_token.empty()) return 0;
    return BeginGenericAPIRequestCore(std::move(a_payload), a_token, a_ticket);
}
bool IsAPIRequestComplete(RE::StaticFunctionTag*, std::int32_t a_requestID)
{
    std::shared_ptr<APIRequestRecord> request;
    {
        std::lock_guard<std::mutex> lock(g_requestMapMutex);
        const auto it = g_requests.find(a_requestID);
        if (it == g_requests.end()) {
            return false;
        }
        request = it->second;
    }

    std::lock_guard<std::mutex> lock(request->mutex);
    return request->completed;
}
bool DidAPIRequestSucceed(RE::StaticFunctionTag*, std::int32_t a_requestID)
{
    std::shared_ptr<APIRequestRecord> request;
    {
        std::lock_guard<std::mutex> lock(g_requestMapMutex);
        const auto it = g_requests.find(a_requestID);
        if (it == g_requests.end()) {
            return false;
        }
        request = it->second;
    }

    std::lock_guard<std::mutex> lock(request->mutex);
    return request->completed && request->succeeded;
}

std::string GetAPIRequestResultType(RE::StaticFunctionTag*, std::int32_t a_requestID)
{
    std::shared_ptr<APIRequestRecord> request;
    {
        std::lock_guard<std::mutex> lock(g_requestMapMutex);
        const auto it = g_requests.find(a_requestID);
        if (it == g_requests.end()) {
            return "Invalid";
        }
        request = it->second;
    }

    std::lock_guard<std::mutex> lock(request->mutex);
    if (!request->completed) {
        return "Pending";
    }
    return request->type;
}
std::int32_t GetAPIRequestIntResult(RE::StaticFunctionTag*, std::int32_t a_requestID)
{
    std::shared_ptr<APIRequestRecord> request;
    {
        std::lock_guard<std::mutex> lock(g_requestMapMutex);
        const auto it = g_requests.find(a_requestID);
        if (it == g_requests.end()) return 0;
        request = it->second;
    }
    std::lock_guard<std::mutex> lock(request->mutex);
    return request->completed && request->succeeded && request->type == "Int"
        ? request->intValue : 0;
}

float GetAPIRequestFloatResult(RE::StaticFunctionTag*, std::int32_t a_requestID)
{
    std::shared_ptr<APIRequestRecord> request;
    {
        std::lock_guard<std::mutex> lock(g_requestMapMutex);
        const auto it = g_requests.find(a_requestID);
        if (it == g_requests.end()) return 0.0f;
        request = it->second;
    }
    std::lock_guard<std::mutex> lock(request->mutex);
    return request->completed && request->succeeded && request->type == "Float"
        ? request->floatValue : 0.0f;
}

bool GetAPIRequestBoolResult(RE::StaticFunctionTag*, std::int32_t a_requestID)
{
    std::shared_ptr<APIRequestRecord> request;
    {
        std::lock_guard<std::mutex> lock(g_requestMapMutex);
        const auto it = g_requests.find(a_requestID);
        if (it == g_requests.end()) return false;
        request = it->second;
    }
    std::lock_guard<std::mutex> lock(request->mutex);
    return request->completed && request->succeeded && request->type == "Bool"
        ? request->boolValue : false;
}

std::string GetAPIRequestStringResult(RE::StaticFunctionTag*, std::int32_t a_requestID)
{
    std::shared_ptr<APIRequestRecord> request;
    {
        std::lock_guard<std::mutex> lock(g_requestMapMutex);
        const auto it = g_requests.find(a_requestID);
        if (it == g_requests.end()) return "";
        request = it->second;
    }
    std::lock_guard<std::mutex> lock(request->mutex);
    return request->completed && request->succeeded && request->type == "String"
        ? request->stringValue : "";
}

bool ReleaseAPIRequest(RE::StaticFunctionTag*, std::int32_t a_requestID)
{
    std::lock_guard<std::mutex> mapLock(g_requestMapMutex);
    const auto it = g_requests.find(a_requestID);
    if (it == g_requests.end()) return false;

    {
        std::lock_guard<std::mutex> requestLock(it->second->mutex);
        if (!it->second->completed) return false;
    }

    g_requests.erase(it);
    return true;
}
std::string GetRuntimeSessionID(RE::StaticFunctionTag*)
{
    if (g_runtimeLoadInProgress.load()) {
        return "";
    }

    const auto generation = g_runtimeSessionGeneration.load();
    const auto sessionID = BuildRuntimeSessionID();

    if (g_runtimeLoadInProgress.load() ||
        g_runtimeSessionGeneration.load() != generation) {
        return "";
    }

    return sessionID;
}

// Queue foundation only: RuleManager routing is introduced in a later checkpoint.
std::string GetRuleActionQueueToken(RE::StaticFunctionTag*)
{
    std::lock_guard<std::mutex> lock(g_requestMapMutex);
    if (RuleActionQueueBlocked()) return "";
    return BuildRuleActionQueueToken();
}

// Positive: accepted ticket; 0: recurring tick coalesced;
// -1: stale token or loading; -2: full; -3: invalid ID / ticket exhaustion.
std::int32_t EnqueueRuleAPIAction(RE::StaticFunctionTag*, std::string a_token,
    std::int32_t a_actionID, std::int32_t a_ruleID, bool a_recurring)
{
    std::lock_guard<std::mutex> lock(g_requestMapMutex);
    if (RuleActionQueueBlocked() || a_token != BuildRuleActionQueueToken()) {
        return -1;
    }
    if (a_actionID < 10000 || a_ruleID < 0 ||
        g_nextRuleActionTicket > 2147483647LL) {
        return -3;
    }
    // Only repeat ticks may be coalesced. Distinct transition events are retained.
    if (a_recurring) {
        const auto sameRule = [a_ruleID](const QueuedRuleAction& item) {
            return item.ruleID == a_ruleID;
        };
        if ((g_activeRuleAction && sameRule(*g_activeRuleAction)) ||
            std::any_of(g_ruleActionQueue.begin(), g_ruleActionQueue.end(), sameRule)) {
            return 0;
        }
    }
    if (g_ruleActionQueue.size() >= kRuleActionQueueCapacity) return -2;
    const auto ticket = static_cast<std::int32_t>(g_nextRuleActionTicket++);
    g_ruleActionQueue.push_back({ticket, a_actionID, a_ruleID, a_recurring, g_ruleActionQueueRevision});
    return ticket;
}

// Fixed-shape result: [status/ticket, actionID, ruleID, recurringFlag].
// 0 means empty, -1 means stale/loading, -2 means another claim is active.
std::vector<std::int32_t> ClaimRuleAPIAction(RE::StaticFunctionTag*, std::string a_token)
{
    std::lock_guard<std::mutex> lock(g_requestMapMutex);
    if (RuleActionQueueBlocked() || a_token != BuildRuleActionQueueToken()) {
        return {-1, 0, 0, 0};
    }
    if (g_activeRuleAction) return {-2, 0, 0, 0};
    if (g_ruleActionQueue.empty()) return {0, 0, 0, 0};
    g_activeRuleAction = g_ruleActionQueue.front();
    g_ruleActionQueue.pop_front();
    const auto& item = *g_activeRuleAction;
    return {item.ticket, item.actionID, item.ruleID, item.recurring ? 1 : 0};
}

bool IsRuleAPIActionClaimCurrent(RE::StaticFunctionTag*, std::string a_token,
    std::int32_t a_ticket)
{
    std::lock_guard<std::mutex> lock(g_requestMapMutex);
    return !RuleActionQueueBlocked() && a_token == BuildRuleActionQueueToken() &&
        g_activeRuleAction && g_activeRuleAction->ticket == a_ticket &&
        g_activeRuleAction->revision == g_ruleActionQueueRevision;
}

// Completion acknowledges the claim, NOT success of the underlying action.
// Ticket IDs are not reused across save loads within a process.
bool FinishRuleAPIAction(RE::StaticFunctionTag*, std::int32_t a_ticket)
{
    std::lock_guard<std::mutex> lock(g_requestMapMutex);
    if (!g_activeRuleAction || g_activeRuleAction->ticket != a_ticket) return false;
    g_activeRuleAction.reset();
    return true;
}

// Future configuration mutation hooks will call this. Active claims remain held
// until acknowledged, so another worker cannot start over an executing action.
std::int32_t InvalidateRuleAPIActionQueue(RE::StaticFunctionTag*)
{
    std::lock_guard<std::mutex> lock(g_requestMapMutex);
    const auto discarded = static_cast<std::int32_t>(g_ruleActionQueue.size());
    InvalidateQueuedRuleActions();
    return discarded;
}

// Mutation tickets are unique within the process, including across save loads.
// Nested configuration operations hold independent tickets.
//
// ARGUS NATIVE RUNTIME RULE INDEX
//

struct RuntimeRuleIndex
{
    std::string token;

    std::unordered_map<
        std::string,
        std::vector<std::int32_t>> booleanRules;

    std::unordered_map<
        std::string,
        std::vector<std::int32_t>> numericRules;
};

RuntimeRuleIndex g_runtimeRuleIndex;

bool NativeRebuildRuntimeRuleIndex(
    RE::StaticFunctionTag*,
    std::string a_token,
    std::vector<std::string> a_booleanNamespaces,
    std::vector<std::string> a_numericNamespaces)
{
    std::lock_guard<std::mutex> lock(g_requestMapMutex);

    if (RuleActionQueueBlocked() ||
        a_token.empty() ||
        a_token != BuildRuleActionQueueToken()) {
        return false;
    }

    if (a_booleanNamespaces.size() > 64 ||
        a_numericNamespaces.size() > 64) {
        return false;
    }

    RuntimeRuleIndex next;
    next.token = a_token;

    std::int32_t booleanCount = 0;
    std::int32_t numericCount = 0;

    for (std::size_t i = 0;
         i < a_booleanNamespaces.size(); ++i) {

        if (!a_booleanNamespaces[i].empty()) {
            next.booleanRules[a_booleanNamespaces[i]]
                .push_back(static_cast<std::int32_t>(i));

            ++booleanCount;
        }
    }

    for (std::size_t i = 0;
         i < a_numericNamespaces.size(); ++i) {

        if (!a_numericNamespaces[i].empty()) {
            next.numericRules[a_numericNamespaces[i]]
                .push_back(static_cast<std::int32_t>(i));

            ++numericCount;
        }
    }

    g_runtimeRuleIndex = std::move(next);

    if (ArgusLogEnabled(7)) {
        SKSE::log::info(
            "[ARGUS RULE INDEX] Rebuilt Boolean={} Numeric={}",
            booleanCount, numericCount);
    }

    return true;
}

std::vector<std::int32_t> NativeGetMatchingRuleIndices(
    RE::StaticFunctionTag*,
    std::string a_token,
    std::string a_namespace,
    bool a_numeric)
{
    std::lock_guard<std::mutex> lock(g_requestMapMutex);

    if (RuleActionQueueBlocked() ||
        a_token.empty() ||
        a_token != BuildRuleActionQueueToken() ||
        g_runtimeRuleIndex.token != a_token) {

        return {-1};
    }

    const auto& index = a_numeric
        ? g_runtimeRuleIndex.numericRules
        : g_runtimeRuleIndex.booleanRules;

    const auto found = index.find(a_namespace);

    if (found == index.end()) {
        return {};
    }

    return found->second;
}

void NativeInvalidateRuntimeRuleIndex(
    RE::StaticFunctionTag*)
{
    std::lock_guard<std::mutex> lock(g_requestMapMutex);
    g_runtimeRuleIndex = RuntimeRuleIndex{};
}

std::int32_t BeginRuleActionMutation(RE::StaticFunctionTag*)
{
    std::lock_guard<std::mutex> lock(g_requestMapMutex);
    InvalidateQueuedRuleActions();
    if (g_nextRuleActionMutationTicket > 2147483647LL) {
        g_ruleActionQueueFaulted = true;
        return 0;
    }
    const auto ticket = static_cast<std::int32_t>(g_nextRuleActionMutationTicket++);
    g_ruleActionMutations.insert(ticket);
    return ticket;
}

bool EndRuleActionMutation(RE::StaticFunctionTag*, std::int32_t a_ticket)
{
    std::lock_guard<std::mutex> lock(g_requestMapMutex);
    if (g_ruleActionMutations.erase(a_ticket) == 0) return false;
    InvalidateQueuedRuleActions();
    return true;
}

// A timeout is not cancellation. Fail closed until a new runtime session,
// rather than allowing a second queued action to overlap a late VM callback.
bool FaultRuleActionQueue(RE::StaticFunctionTag*, std::int32_t a_ticket)
{
    std::lock_guard<std::mutex> lock(g_requestMapMutex);
    if (!g_activeRuleAction || g_activeRuleAction->ticket != a_ticket ||
        !g_activeRuleAction->dispatchCommitted) return false;
    g_ruleActionQueueFaulted = true;
    InvalidateQueuedRuleActions();
    return true;
}

// Explicitly detach a request record, including incomplete records. The callback
// owns a shared_ptr, so detaching does not invalidate its storage or cancel a call.
// Existing ReleaseAPIRequest semantics are deliberately unchanged.
bool AbandonAPIRequest(RE::StaticFunctionTag*, std::int32_t a_requestID)
{
    std::lock_guard<std::mutex> lock(g_requestMapMutex);
    return g_requests.erase(a_requestID) != 0;
}

bool BridgeIsReady(RE::StaticFunctionTag*)
{
    return !g_runtimeLoadInProgress.load();
}
bool ArgumentCatalogueIsReady(RE::StaticFunctionTag*)
{

    if (!g_argumentCatalogueDataLoaded.load()) {
        return false;
    }

    auto* handler = RE::TESDataHandler::GetSingleton();

    if (!handler) {
        return false;
    }

    return handler->GetLoadedModCount() > 0 &&
           handler->GetLoadedMods() != nullptr;
}

std::int32_t ArgumentCatalogueGetLoadedPluginCount(RE::StaticFunctionTag*)
{
    auto* handler = RE::TESDataHandler::GetSingleton();

    if (!handler || !ArgumentCatalogueIsReady(nullptr)) {
        return 0;
    }

    return static_cast<std::int32_t>(handler->GetLoadedModCount()) +
           static_cast<std::int32_t>(handler->GetLoadedLightModCount());
}

std::string ArgumentCatalogueGetLoadedPluginName(
    RE::StaticFunctionTag*,
    std::int32_t a_index)
{
    auto* handler = RE::TESDataHandler::GetSingleton();

    if (!handler || !ArgumentCatalogueIsReady(nullptr) || a_index < 0) {
        return "";
    }

    const auto standardCount =
        static_cast<std::int32_t>(handler->GetLoadedModCount());

    const auto lightCount =
        static_cast<std::int32_t>(handler->GetLoadedLightModCount());

    const RE::TESFile* file = nullptr;

    if (a_index < standardCount) {

        auto files = handler->GetLoadedMods();

        if (files) {
            file = files[a_index];
        }

    } else {

        const auto lightIndex = a_index - standardCount;

        if (lightIndex >= lightCount) {
            return "";
        }

        auto files = handler->GetLoadedLightMods();

        if (files) {
            file = files[lightIndex];
        }
    }

    if (!file) {
        return "";
    }

    return std::string(file->GetFilename());
}


static_assert(
    RE::BSScript::is_array_v<std::vector<std::int32_t>>,
    "Integer vector must be recognized as a Papyrus array."
);

static_assert(
    RE::BSScript::is_return_convertible_v<std::vector<std::int32_t>>,
    "Integer vector must be a valid Papyrus return type."
);

bool ArgumentCatalogueIsSearchReady(RE::StaticFunctionTag*)
{
    return g_argumentCatalogueSnapshotReady.load();
}

std::vector<std::int32_t> ArgumentCatalogueSearchForms(
    RE::StaticFunctionTag*,
    std::string a_search,
    std::string a_plugin,
    std::int32_t a_formType)
{
    if (!g_argumentCatalogueSnapshotReady.load()) {
        return {-1};
    }

    switch (a_formType) {
        case 0:
        case 4:
        case 11:
        case 14:
        case 21:
        case 22:
        case 26:
        case 27:
        case 30:
        case 32:
        case 41:
        case 42:
        case 43:
        case 45:
        case 46:
        case 91:
        case 92:
            break;
        default:
            return {-1};
    }

    try {
        const auto result = SearchArgumentCatalogue(
            a_search,
            a_plugin,
            static_cast<RE::FormType>(a_formType));

        if (result.totalMatches > 0x7FFFFFFF) {
            return {-1};
        }

        std::vector<std::int32_t> output;
        output.reserve(result.recordIndices.size() + 1);

        output.push_back(
            static_cast<std::int32_t>(result.totalMatches));

        for (const auto index : result.recordIndices) {
            if (index > 0x7FFFFFFF) {
                return {-1};
            }

            output.push_back(
                static_cast<std::int32_t>(index));
        }

        return output;
    }
    catch (...) {
        SKSE::log::error("PSF Catalogue: Native search failed.");
        return {-1};
    }
}

const ArgumentCatalogueRecord* GetArgumentCatalogueRecord(
    std::int32_t a_index)
{
    if (!g_argumentCatalogueSnapshotReady.load() ||
        a_index < 0 ||
        static_cast<std::size_t>(a_index) >=
            g_argumentCatalogueRecords.size()) {
        return nullptr;
    }

    return &g_argumentCatalogueRecords[
        static_cast<std::size_t>(a_index)];
}

std::string ArgumentCatalogueGetRecordName(
    RE::StaticFunctionTag*,
    std::int32_t a_index)
{
    const auto* record = GetArgumentCatalogueRecord(a_index);
    return record ? record->displayName : "";
}

std::string ArgumentCatalogueGetRecordEditorID(
    RE::StaticFunctionTag*,
    std::int32_t a_index)
{
    const auto* record = GetArgumentCatalogueRecord(a_index);
    return record ? record->editorID : "";
}

std::string ArgumentCatalogueGetRecordPlugin(
    RE::StaticFunctionTag*,
    std::int32_t a_index)
{
    const auto* record = GetArgumentCatalogueRecord(a_index);
    return record ? record->pluginName : "";
}

std::string ArgumentCatalogueGetRecordLocalFormID(
    RE::StaticFunctionTag*,
    std::int32_t a_index)
{
    const auto* record = GetArgumentCatalogueRecord(a_index);

    return record
        ? CatalogueFormatLocalFormID(record->localFormID)
        : "";
}

std::int32_t ArgumentCatalogueGetRecordFormType(
    RE::StaticFunctionTag*,
    std::int32_t a_index)
{
    const auto* record = GetArgumentCatalogueRecord(a_index);

    return record
        ? static_cast<std::int32_t>(record->formType)
        : -1;
}



// PSF_NATIVE_API_SEARCH_V1

bool NativeAPISearchIsReady(RE::StaticFunctionTag*)
{
    return g_nativeAPIIndexReady.load();
}

std::int32_t NativeAPISearchGetScriptCount(RE::StaticFunctionTag*)
{
    if (!g_nativeAPIIndexReady.load())
        return 0;

    return static_cast<std::int32_t>(
        g_nativeAPIScripts.size());
}

std::int32_t NativeAPISearchGetFunctionCount(RE::StaticFunctionTag*)
{
    if (!g_nativeAPIIndexReady.load())
        return 0;

    return static_cast<std::int32_t>(
        g_nativeAPIFunctions.size());
}

// Exact internal lookup. The index is immutable after readiness is published.
std::int32_t NativeAPIFindScriptExact(RE::StaticFunctionTag*, std::string name)
{
    if (!g_nativeAPIIndexReady.load() || name.empty()) return -1;
    const auto key = CatalogueToLower(name);
    for (std::size_t i = 0; i < g_nativeAPIScripts.size(); ++i) {
        if (g_nativeAPIScripts[i].searchName == key)
            return static_cast<std::int32_t>(i);
    }
    return -1;
}

// Returns the LOCAL function index, not the global search result index.
std::int32_t NativeAPIFindFunctionExact(RE::StaticFunctionTag*, std::int32_t scope, std::string name)
{
    if (!g_nativeAPIIndexReady.load() || name.empty() || scope < 0 ||
        static_cast<std::size_t>(scope) >= g_nativeAPIScripts.size()) return -1;
    const auto key = g_nativeAPIScripts[scope].searchName + "." + CatalogueToLower(name);
    for (const auto& fn : g_nativeAPIFunctions) {
        if (fn.scriptIndex == scope && fn.searchName == key) return fn.functionIndex;
    }
    return -1;
}

std::vector<std::int32_t> NativeAPISearchScripts(
    RE::StaticFunctionTag*,
    std::string searchText,
    std::int32_t category,
    std::vector<std::string> favourites)
{
    std::vector<std::int32_t> results;

    if (!g_nativeAPIIndexReady.load())
        return results;

    const auto search = CatalogueToLower(searchText);

    const std::unordered_set<std::string> commonScripts = {
        "actor", "actorbase", "game", "objectreference",
        "spell", "weather", "utility", "quest", "form",
        "magiceffect", "activemagiceffect", "globalvariable",
        "faction", "cell", "location", "race", "armor",
        "weapon", "potion", "shout", "perk", "keyword",
        "input", "ui", "math", "stringutil", "skse"
    };

    std::unordered_set<std::string> favouriteNames;

    for (const auto& name : favourites)
        favouriteNames.insert(CatalogueToLower(name));

    for (std::size_t i = 0;
         i < g_nativeAPIScripts.size(); ++i)
    {
        const auto& script = g_nativeAPIScripts[i];

        if (script.searchName.empty())
            continue;

        bool matches = false;

        if (!search.empty())
        {
            matches = script.searchName.find(search)
                != std::string::npos;
        }
        else
        {
            const char first = script.searchName.front();

            switch (category)
            {
                case -1:
                    matches = true;
                    break;

                case 0:
                    matches = commonScripts.contains(
                        script.searchName);
                    break;

                case 1:
                    matches = favouriteNames.contains(
                        script.searchName);
                    break;

                case 2:
                    matches = first >= 'a' && first <= 'f';
                    break;

                case 3:
                    matches = first >= 'g' && first <= 'k';
                    break;

                case 4:
                    matches = first >= 'l' && first <= 'p';
                    break;

                case 5:
                    matches = first >= 'q' && first <= 'u';
                    break;

                case 6:
                    matches = first >= 'v' && first <= 'z';
                    break;

                case 7:
                    matches = first < 'a' || first > 'z';
                    break;
            }
        }

        if (matches)
        {
            results.push_back(
                static_cast<std::int32_t>(i));

            if (results.size() >= 64)
                break;
        }
    }

    return results;
}

std::vector<std::int32_t> NativeAPISearchFunctions(
    RE::StaticFunctionTag*,
    std::string searchText,
    std::int32_t scriptScope)
{
    std::vector<std::int32_t> results;

    if (!g_nativeAPIIndexReady.load())
        return results;

    if (scriptScope < -1 ||
        scriptScope >= static_cast<std::int32_t>(
            g_nativeAPIScripts.size()))
        return results;

    const auto search = CatalogueToLower(searchText);

    for (std::size_t i = 0;
         i < g_nativeAPIFunctions.size(); ++i)
    {
        const auto& function = g_nativeAPIFunctions[i];

        if (scriptScope >= 0 &&
            function.scriptIndex != scriptScope)
            continue;

        if (!search.empty() &&
            function.searchName.find(search)
                == std::string::npos)
            continue;

        results.push_back(
            static_cast<std::int32_t>(i));

        if (results.size() >= 64)
            break;
    }

    return results;
}

std::string NativeAPISearchGetScriptName(
    RE::StaticFunctionTag*,
    std::int32_t index)
{
    if (!g_nativeAPIIndexReady.load() ||
        index < 0 ||
        index >= static_cast<std::int32_t>(
            g_nativeAPIScripts.size()))
        return "";

    return g_nativeAPIScripts[index].name;
}

std::string NativeAPISearchGetFunctionName(
    RE::StaticFunctionTag*,
    std::int32_t index)
{
    if (!g_nativeAPIIndexReady.load() ||
        index < 0 ||
        index >= static_cast<std::int32_t>(
            g_nativeAPIFunctions.size()))
        return "";

    return g_nativeAPIFunctions[index].name;
}

std::int32_t NativeAPISearchGetFunctionScriptIndex(
    RE::StaticFunctionTag*,
    std::int32_t index)
{
    if (!g_nativeAPIIndexReady.load() ||
        index < 0 ||
        index >= static_cast<std::int32_t>(
            g_nativeAPIFunctions.size()))
        return -1;

    return g_nativeAPIFunctions[index].scriptIndex;
}

std::int32_t NativeAPISearchGetFunctionLocalIndex(
    RE::StaticFunctionTag*,
    std::int32_t index)
{
    if (!g_nativeAPIIndexReady.load() ||
        index < 0 ||
        index >= static_cast<std::int32_t>(
            g_nativeAPIFunctions.size()))
        return -1;

    return g_nativeAPIFunctions[index].functionIndex;
}

static std::string DescribeAPIType(
    const RE::BSScript::TypeInfo& type)
{
    using Raw = RE::BSScript::TypeInfo::RawType;

    if (type.IsArray()) return "";

    switch (type.GetRawType()) {
        case Raw::kNone:   return "None";
        case Raw::kInt:    return "Int";
        case Raw::kFloat:  return "Float";
        case Raw::kBool:   return "Bool";
        case Raw::kString: return "String";
        default: break;
    }

    if (type.IsObject()) {
        auto* objectType = type.GetTypeInfo();

        if (objectType && objectType->GetName()) {
            return objectType->GetName();
        }
    }

    return "";
}

static std::string NativeInspectGlobalAPISignature(
    RE::StaticFunctionTag*,
    std::string scriptName,
    std::string functionName)
{
    if (scriptName.empty() || functionName.empty()) {
        return "";
    }

    auto* vm =
        RE::BSScript::Internal::VirtualMachine::GetSingleton();

    if (!vm) return "";

    RE::BSTSmartPointer<RE::BSScript::ObjectTypeInfo> info;

    if (!vm->GetScriptObjectType(
            RE::BSFixedString(scriptName), info) ||
        !info || !info->IsLinkedValid()) {
        return "";
    }

    const auto count = info->GetNumGlobalFuncs();

    if (count == 0) return "";

    const auto* functions = info->GetGlobalFuncIter();

    if (!functions) return "";

    for (std::uint32_t i = 0; i < count; ++i) {

        const auto& fn = functions[i].func;

        if (!fn ||
            fn->GetName() != RE::BSFixedString(functionName) ||
            !fn->GetIsStatic()) {
            continue;
        }

        auto returnType = DescribeAPIType(fn->GetReturnType());

        if (returnType.empty()) return "";

        std::string signature =
            "G|" + returnType + "|" +
            std::to_string(fn->GetParamCount());

        for (std::uint32_t p = 0;
             p < fn->GetParamCount(); ++p) {

            RE::BSFixedString paramName;
            RE::BSScript::TypeInfo paramType;

            fn->GetParam(p, paramName, paramType);

            auto kind = DescribeAPIType(paramType);

            if (kind.empty()) return "";

            signature += "|" + kind;
        }

        return signature;
    }

    return "";
}

static std::string NativeInspectInstanceAPISignature(
    RE::StaticFunctionTag*,
    std::string scriptName,
    std::string functionName)
{
    if (scriptName.empty() || functionName.empty()) {
        return "";
    }

    auto* vm =
        RE::BSScript::Internal::VirtualMachine::GetSingleton();

    if (!vm) return "";

    RE::BSTSmartPointer<RE::BSScript::ObjectTypeInfo> info;

    if (!vm->GetScriptObjectType(
            RE::BSFixedString(scriptName), info) ||
        !info || !info->IsLinkedValid()) {
        return "";
    }

    const auto count = info->GetNumMemberFuncs();

    if (count == 0) return "";

    const auto* functions = info->GetMemberFuncIter();

    if (!functions) return "";

    for (std::uint32_t i = 0; i < count; ++i) {

        const auto& fn = functions[i].func;

        if (!fn ||
            fn->GetName() != RE::BSFixedString(functionName) ||
            fn->GetIsStatic()) {
            continue;
        }

        auto returnType = DescribeAPIType(fn->GetReturnType());

        if (returnType.empty()) return "";

        std::string signature =
            "I|" + returnType + "|" +
            std::to_string(fn->GetParamCount());

        for (std::uint32_t p = 0;
             p < fn->GetParamCount(); ++p) {

            RE::BSFixedString paramName;
            RE::BSScript::TypeInfo paramType;

            fn->GetParam(p, paramName, paramType);

            auto kind = DescribeAPIType(paramType);

            if (kind.empty()) return "";

            signature += "|" + kind;
        }

        return signature;
    }

    return "";
}

bool RegisterPapyrusFunctions(RE::BSScript::IVirtualMachine* vm)
{
    if (!vm) {
        SKSE::log::error("PSF Bridge: Papyrus VM is null during registration.");
        return false;
    }



    vm->RegisterFunction("SetCategoryEnabled", "PSFLogging", NativeSetLogCategory);
    vm->RegisterFunction("IsCategoryEnabled", "PSFLogging", NativeIsLogCategoryEnabled);
    vm->RegisterFunction("WriteLog", "PSFLogging", NativeWriteArgusLog);
    vm->RegisterFunction("WriteNotification", "PSFLogging", NativeWriteArgusNotification);

    vm->RegisterFunction("IsReady", "PSFAPISearch", NativeAPISearchIsReady);
    vm->RegisterFunction("GetScriptCount", "PSFAPISearch", NativeAPISearchGetScriptCount);
    vm->RegisterFunction("GetFunctionCount", "PSFAPISearch", NativeAPISearchGetFunctionCount);
    vm->RegisterFunction("FindScriptExact", "PSFAPISearch", NativeAPIFindScriptExact);
    vm->RegisterFunction("FindFunctionExact", "PSFAPISearch", NativeAPIFindFunctionExact);
    vm->RegisterFunction("SearchScripts", "PSFAPISearch", NativeAPISearchScripts);
    vm->RegisterFunction("SearchFunctions", "PSFAPISearch", NativeAPISearchFunctions);
    vm->RegisterFunction("GetScriptName", "PSFAPISearch", NativeAPISearchGetScriptName);
    vm->RegisterFunction("GetFunctionName", "PSFAPISearch", NativeAPISearchGetFunctionName);
    vm->RegisterFunction("GetFunctionScriptIndex", "PSFAPISearch", NativeAPISearchGetFunctionScriptIndex);
    vm->RegisterFunction("GetFunctionLocalIndex", "PSFAPISearch", NativeAPISearchGetFunctionLocalIndex);

    vm->RegisterFunction("InspectGlobalAPISignature", "PSFAPIExecutionManager", NativeInspectGlobalAPISignature);
    vm->RegisterFunction("InspectInstanceAPISignature", "PSFAPIExecutionManager", NativeInspectInstanceAPISignature);
    vm->RegisterFunction("BeginAPIRequest", "PSFAPIExecutionManager", BeginAPIRequest);
    vm->RegisterFunction("BeginGenericAPIRequest", "PSFAPIExecutionManager", BeginGenericAPIRequest);
    vm->RegisterFunction("BeginQueuedGenericAPIRequest", "PSFAPIExecutionManager", BeginQueuedGenericAPIRequest);
    vm->RegisterFunction("SelectPollingSlots", "PSFAPIExecutionManager", SelectPollingSlots);
    vm->RegisterFunction("BeginPollingBatch", "PSFAPIExecutionManager", BeginPollingBatch);
    vm->RegisterFunction("GetPollingBatchStatus", "PSFAPIExecutionManager", GetPollingBatchStatus);
    vm->RegisterFunction("IsAPIRequestComplete", "PSFAPIExecutionManager", IsAPIRequestComplete);
    vm->RegisterFunction("DidAPIRequestSucceed", "PSFAPIExecutionManager", DidAPIRequestSucceed);
    vm->RegisterFunction("GetAPIRequestResultType", "PSFAPIExecutionManager", GetAPIRequestResultType);
    vm->RegisterFunction("GetAPIRequestIntResult", "PSFAPIExecutionManager", GetAPIRequestIntResult);
    vm->RegisterFunction("GetAPIRequestFloatResult", "PSFAPIExecutionManager", GetAPIRequestFloatResult);
    vm->RegisterFunction("GetAPIRequestBoolResult", "PSFAPIExecutionManager", GetAPIRequestBoolResult);
    vm->RegisterFunction("GetAPIRequestStringResult", "PSFAPIExecutionManager", GetAPIRequestStringResult);
    vm->RegisterFunction("ReleaseAPIRequest", "PSFAPIExecutionManager", ReleaseAPIRequest);
    vm->RegisterFunction("BridgeIsReady", "PSFAPIExecutionManager", BridgeIsReady);
    vm->RegisterFunction("GetRuntimeSessionID", "PSFAPIExecutionManager", GetRuntimeSessionID);
    vm->RegisterFunction("GetRuleActionQueueToken", "PSFAPIExecutionManager", GetRuleActionQueueToken);
    vm->RegisterFunction("EnqueueRuleAPIAction", "PSFAPIExecutionManager", EnqueueRuleAPIAction);
    vm->RegisterFunction("ClaimRuleAPIAction", "PSFAPIExecutionManager", ClaimRuleAPIAction);
    vm->RegisterFunction("IsRuleAPIActionClaimCurrent", "PSFAPIExecutionManager", IsRuleAPIActionClaimCurrent);
    vm->RegisterFunction("FinishRuleAPIAction", "PSFAPIExecutionManager", FinishRuleAPIAction);
    vm->RegisterFunction("InvalidateRuleAPIActionQueue", "PSFAPIExecutionManager", InvalidateRuleAPIActionQueue);
    vm->RegisterFunction("RebuildRuntimeRuleIndex", "PSFAPIExecutionManager", NativeRebuildRuntimeRuleIndex);
    vm->RegisterFunction("GetMatchingRuleIndices", "PSFAPIExecutionManager", NativeGetMatchingRuleIndices);
    vm->RegisterFunction("InvalidateRuntimeRuleIndex", "PSFAPIExecutionManager", NativeInvalidateRuntimeRuleIndex);
    vm->RegisterFunction("BeginRuleActionMutation", "PSFAPIExecutionManager", BeginRuleActionMutation);
    vm->RegisterFunction("EndRuleActionMutation", "PSFAPIExecutionManager", EndRuleActionMutation);
    vm->RegisterFunction("FaultRuleActionQueue", "PSFAPIExecutionManager", FaultRuleActionQueue);
    vm->RegisterFunction("AbandonAPIRequest", "PSFAPIExecutionManager", AbandonAPIRequest);

    vm->RegisterFunction("IsCatalogueReady", "PSFArgumentCatalogue", ArgumentCatalogueIsReady);
    vm->RegisterFunction("GetLoadedPluginCount", "PSFArgumentCatalogue", ArgumentCatalogueGetLoadedPluginCount);
    vm->RegisterFunction("GetLoadedPluginName", "PSFArgumentCatalogue", ArgumentCatalogueGetLoadedPluginName);
    vm->RegisterFunction("IsSearchReady", "PSFArgumentCatalogue", ArgumentCatalogueIsSearchReady);
    vm->RegisterFunction("SearchForms", "PSFArgumentCatalogue", ArgumentCatalogueSearchForms);
    vm->RegisterFunction("GetRecordName", "PSFArgumentCatalogue", ArgumentCatalogueGetRecordName);
    vm->RegisterFunction("GetRecordEditorID", "PSFArgumentCatalogue", ArgumentCatalogueGetRecordEditorID);
    vm->RegisterFunction("GetRecordPlugin", "PSFArgumentCatalogue", ArgumentCatalogueGetRecordPlugin);
    vm->RegisterFunction("GetRecordLocalFormID", "PSFArgumentCatalogue", ArgumentCatalogueGetRecordLocalFormID);
    vm->RegisterFunction("GetRecordFormType", "PSFArgumentCatalogue", ArgumentCatalogueGetRecordFormType);


    SKSE::log::info("PSF Bridge: Papyrus native functions registered.");
    return true;
}
SKSEPluginLoad(const SKSE::LoadInterface* skse)
{
    SKSE::Init(skse);
    auto* papyrus = SKSE::GetPapyrusInterface();

    if (!papyrus) {
        SKSE::log::error("PSF Bridge: Papyrus interface unavailable.");
        return false;
    }

    if (!papyrus->Register(RegisterPapyrusFunctions)) {
        SKSE::log::error("PSF Bridge: Papyrus registration failed.");
        return false;
    }

    SKSE::log::info("PSF Bridge: Papyrus registration callback registered.");
    SKSE::log::info("PSF-SKSE Bridge loaded.");

    auto* messaging = SKSE::GetMessagingInterface();

    if (!messaging) {
        SKSE::log::error(
            "PSF Bridge: Messaging interface unavailable."
        );
        return false;
    }

    if (!messaging->RegisterListener(OnSKSEMessage)) {
        SKSE::log::error(
            "PSF Bridge: Failed to register SKSE message listener."
        );
        return false;
    }

    return true;
}


