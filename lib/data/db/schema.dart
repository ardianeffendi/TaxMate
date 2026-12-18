// Drift table definitions (run `dart run build_runner build` to generate schema.g.dart).
// Model is graph-shaped but physically relational: core links are FK join tables,
// soft/evolving relationships go in the generic [Links] table. See docs/ARCHITECTURE.md.
import 'package:drift/drift.dart';

class TaxYears extends Table {
  TextColumn get id => text()(); // e.g. "2026-27"
  DateTimeColumn get startsOn => dateTime()();
  DateTimeColumn get endsOn => dateTime()();
  @override
  Set<Column> get primaryKey => {id};
}

class Documents extends Table {
  TextColumn get id => text()();
  TextColumn get taxYearId => text().references(TaxYears, #id)();
  TextColumn get contentHash => text().unique()(); // idempotent ingest
  TextColumn get fileName => text()();
  TextColumn get mimeType => text()();
  TextColumn get kind => text()(); // receipt|payslip|bank_statement|invoice|other
  TextColumn get localPath => text()();
  TextColumn get status => text().withDefault(const Constant('pending'))(); // pending|converting|converted|needs_review
  DateTimeColumn get importedAt => dateTime()();
  @override
  Set<Column> get primaryKey => {id};
}

/// Raw, REDACTED extraction output. Versioned JSON = the KV-style part of the model.
class Extractions extends Table {
  TextColumn get id => text()();
  TextColumn get documentId => text().references(Documents, #id)();
  IntColumn get schemaVersion => integer()();
  TextColumn get engine => text()(); // mlkit|pdf_text|csv
  RealColumn get confidence => real().nullable()();
  TextColumn get payloadJson => text()();
  @override
  Set<Column> get primaryKey => {id};
}

/// A user-confirmed record (receipt line, transaction). Category is the USER's choice.
class Entries extends Table {
  TextColumn get id => text()();
  TextColumn get taxYearId => text().references(TaxYears, #id)();
  DateTimeColumn get occurredOn => dateTime().nullable()();
  TextColumn get vendor => text().nullable()();
  IntColumn get amountCents => integer().nullable()();
  IntColumn get gstCents => integer().nullable()();
  TextColumn get userCategory => text().nullable()(); // ATO label chosen by user, e.g. "D5"
  IntColumn get userBusinessUsePct => integer().nullable()(); // user's own figure, never suggested by app
  TextColumn get notes => text().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

/// Evidence: which documents back which entries (FK join, both directions indexed).
class EvidenceLinks extends Table {
  TextColumn get entryId => text().references(Entries, #id)();
  TextColumn get documentId => text().references(Documents, #id)();
  @override
  Set<Column> get primaryKey => {entryId, documentId};
}

/// Generic edge table for soft relationships (duplicate_of, same_vendor, ai_suggested...).
class Links extends Table {
  TextColumn get id => text()();
  TextColumn get srcType => text()();
  TextColumn get srcId => text()();
  TextColumn get dstType => text()();
  TextColumn get dstId => text()();
  TextColumn get rel => text()();
  TextColumn get propsJson => text().nullable()();
  TextColumn get source => text()(); // user|ocr|ai
  DateTimeColumn get createdAt => dateTime()();
  @override
  Set<Column> get primaryKey => {id};
}

/// Append-only history (latest state lives in the tables above).
class AuditEvents extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get field => text()();
  TextColumn get oldValue => text().nullable()();
  TextColumn get newValue => text().nullable()();
  TextColumn get actor => text()(); // user|ocr
  DateTimeColumn get at => dateTime()();
}

class Reports extends Table {
  TextColumn get id => text()();
  TextColumn get taxYearId => text().references(TaxYears, #id)();
  TextColumn get reportType => text()(); // records_summary|explainer|agent_questions
  TextColumn get markdown => text()();
  BoolColumn get guardPassed => boolean()();
  DateTimeColumn get createdAt => dateTime()();
  @override
  Set<Column> get primaryKey => {id};
}
