/// Entry point of the smart search: Apple Intelligence when the device offers it,
/// otherwise (or if the model fails) the built-in French rules.
enum SmartSearchInterpreter {
    static var preferredEngine: SmartSearchEngine {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *), AppleIntelligenceSearch.isAvailable {
            return .appleIntelligence
        }
        #endif
        return .builtIn
    }

    static func interpret(_ request: String) async -> SmartSearchInterpretation {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *), AppleIntelligenceSearch.isAvailable {
            if let interpretation = try? await AppleIntelligenceSearch.interpret(request), !interpretation.isEmpty {
                return interpretation
            }
        }
        #endif
        return SmartSearchParser.parse(request)
    }
}
