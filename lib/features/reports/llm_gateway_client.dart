/// Phase 3. Talks ONLY to the TaxMate gateway; the Anthropic key never ships in the app.
enum ReportType { recordsSummary, explainer, agentQuestions }

class GatewayReport {
  const GatewayReport({required this.markdown, required this.guardPassed});
  final String markdown;
  final bool guardPassed;
}

abstract class LlmGatewayClient {
  /// [records] must already be redacted (see Redactor).
  Future<GatewayReport> generate({
    required ReportType type,
    required String financialYear,
    required String records,
    String? question,
  });
}
