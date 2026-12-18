// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

import '../application/analyze_audio_integrity_use_case.dart' as _i83;
import '../application/apply_organization_use_case.dart' as _i620;
import '../application/backup_database_use_case.dart' as _i369;
import '../application/detect_duplicates_use_case.dart' as _i806;
import '../application/enqueue_integrity_jobs_use_case.dart' as _i179;
import '../application/enrich_metadata_use_case.dart' as _i993;
import '../application/execute_undo_use_case.dart' as _i280;
import '../application/export_logs_use_case.dart' as _i908;
import '../application/handle_corrupted_file_use_case.dart' as _i1054;
import '../application/preview_organization_use_case.dart' as _i331;
import '../application/resolve_duplicates_use_case.dart' as _i335;
import '../application/restore_database_use_case.dart' as _i229;
import '../application/route_unknown_songs_use_case.dart' as _i189;
import '../application/scan_and_enqueue_use_case.dart' as _i970;
import '../bootstrap/bootstrap.dart' as _i944;
import '../core/config/provider_secrets.dart' as _i185;
import '../core/logging/app_logger.dart' as _i412;
import '../data/dashboard/drift_dashboard_repository.dart' as _i65;
import '../data/library/drift_scan_evidence_repository.dart' as _scanEvidence;
import '../domain/repositories/scan_evidence_repository.dart' as _scanDomain;
import '../data/integrity/drift_integrity_repository.dart' as _i88;
import '../data/job_queue/drift_job_queue_repository.dart' as _i124;
import '../data/job_queue/file_operation_journal.dart' as _i472;
import '../data/job_queue/job_executor.dart' as _i365;
import '../data/library/drift_music_library_repository.dart' as _i834;
import '../data/network/api_rate_limiter.dart' as _i94;
import '../data/network/provider_http_client.dart' as _i1032;
import '../data/network/provider_response_cache_store.dart' as _i732;
import '../data/plugins/acoustid_plugin.dart' as _i643;
import '../data/plugins/metadata_plugin_registry.dart' as _i405;
import '../data/plugins/musicbrainz_plugin.dart' as _i16;
import '../data/scanner/local_directory_scanner.dart' as _i543;
import '../data/settings/drift_settings_repository.dart' as _i201;
import '../data/settings/job_concurrency_controller.dart' as _i89;
import '../data/tags/rust_tag_editor_repository.dart' as _i416;
import '../db/app_database.dart' as _i951;
import '../domain/plugins/i_metadata_provider_plugin.dart' as _i513;
import '../domain/repositories/i_dashboard_repository.dart' as _i274;
import '../domain/repositories/i_integrity_repository.dart' as _i112;
import '../domain/repositories/i_job_queue_repository.dart' as _i854;
import '../domain/repositories/i_music_library_repository.dart' as _i294;
import '../domain/repositories/i_settings_repository.dart' as _i881;
import '../domain/repositories/i_tag_editor_repository.dart' as _i842;
import '../domain/services/metadata_cleaning_service.dart' as _i486;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    gh.factory<_i331.PreviewOrganizationUseCase>(
      () => _i331.PreviewOrganizationUseCase(),
    );
    gh.factory<_i189.RouteUnknownSongsUseCase>(
      () => _i189.RouteUnknownSongsUseCase(),
    );
    gh.lazySingleton<_i94.ApiRateLimiter>(() => _i94.ApiRateLimiter());
    gh.lazySingleton<_i89.JobConcurrencyController>(
      () => _i89.JobConcurrencyController(),
    );
    gh.lazySingleton<_i951.AppDatabase>(() => _i951.AppDatabase());
    gh.lazySingleton<_i412.AppLogger>(() => _i412.AppLoggerImpl());
    gh.lazySingleton<_i842.ITagEditorRepository>(
      () => _i416.RustTagEditorRepository(gh<_i412.AppLogger>()),
    );
    gh.factory<_i908.ExportLogsUseCase>(
      () => _i908.ExportLogsUseCase(gh<_i412.AppLogger>()),
    );
    gh.lazySingleton<_i543.LocalDirectoryScanner>(
      () => _i543.LocalDirectoryScanner(gh<_i412.AppLogger>()),
    );
    gh.lazySingleton<_i732.ProviderResponseCacheStore>(
      () => _i732.ProviderResponseCacheStore(gh<_i951.AppDatabase>()),
    );
    gh.lazySingleton<_i185.ProviderSecrets>(
      () => _i185.ProviderSecrets(gh<String>()),
    );
    gh.factory<_i280.ExecuteUndoUseCase>(
      () => _i280.ExecuteUndoUseCase(gh<_i842.ITagEditorRepository>()),
    );
    gh.lazySingleton<_i486.MetadataCleaningService>(
      () => _i486.MetadataCleaningService(
        config: gh<_i486.MetadataCleaningConfig>(),
      ),
    );
    gh.lazySingleton<_i881.ISettingsRepository>(
      () => _i201.DriftSettingsRepository(
        gh<_i951.AppDatabase>(),
        gh<_i412.AppLogger>(),
      ),
    );
    gh.lazySingleton<_i1032.ProviderHttpClient>(
      () => _i1032.ProviderHttpClient(
        gh<_i732.ProviderResponseCacheStore>(),
        gh<_i94.ApiRateLimiter>(),
        gh<_i412.AppLogger>(),
      ),
    );
    gh.factory<_i944.BootstrapUseCase>(
      () => _i944.BootstrapUseCase(
        gh<_i412.AppLogger>(),
        gh<_i951.AppDatabase>(),
      ),
    );
    gh.lazySingleton<_i274.IDashboardRepository>(
      () => _i65.DriftDashboardRepository(
        gh<_i951.AppDatabase>(),
        gh<_i412.AppLogger>(),
      ),
    );
    gh.lazySingleton<_i294.IMusicLibraryRepository>(
      () => _i834.DriftMusicLibraryRepository(
        gh<_i951.AppDatabase>(),
        gh<_i412.AppLogger>(),
      ),
    );
    gh.lazySingleton<_i486.MetadataCleaningConfig>(
      () => _i486.MetadataCleaningConfig(
        adDomains: gh<List<String>>(),
        adWords: gh<List<String>>(),
        qualityTokens: gh<List<String>>(),
      ),
    );
    gh.lazySingleton<_i854.IJobQueueRepository>(
      () => _i124.DriftJobQueueRepository(
        gh<_i951.AppDatabase>(),
        gh<_i412.AppLogger>(),
      ),
    );
    gh.factory<_i179.EnqueueIntegrityJobsUseCase>(
      () => _i179.EnqueueIntegrityJobsUseCase(gh<_i854.IJobQueueRepository>()),
    );
    gh.lazySingleton<_i112.IIntegrityRepository>(
      () => _i88.DriftIntegrityRepository(
        gh<_i951.AppDatabase>(),
        gh<_i412.AppLogger>(),
      ),
    );
    gh.factory<_i369.BackupDatabaseUseCase>(
      () => _i369.BackupDatabaseUseCase(
        gh<_i951.AppDatabase>(),
        gh<_i412.AppLogger>(),
      ),
    );
    gh.factory<_i229.RestoreDatabaseUseCase>(
      () => _i229.RestoreDatabaseUseCase(
        gh<_i951.AppDatabase>(),
        gh<_i412.AppLogger>(),
      ),
    );
    gh.factory<_i620.ApplyOrganizationUseCase>(
      () => _i620.ApplyOrganizationUseCase(
        gh<_i842.ITagEditorRepository>(),
        gh<_i854.IJobQueueRepository>(),
        gh<_i294.IMusicLibraryRepository>(),
        _i472.FileOperationJournal(gh<_i951.AppDatabase>()),
      ),
    );
    gh.lazySingleton<_i513.IMetadataProviderPlugin>(
      () => _i16.MusicBrainzPlugin(
        gh<_i1032.ProviderHttpClient>(),
        gh<_i185.ProviderSecrets>(),
      ),
      instanceName: 'musicbrainz',
    );
    gh.factory<_i335.ResolveDuplicatesUseCase>(
      () => _i335.ResolveDuplicatesUseCase(
        gh<_i112.IIntegrityRepository>(),
        gh<_i294.IMusicLibraryRepository>(),
        gh<_i854.IJobQueueRepository>(),
        gh<_i412.AppLogger>(),
      ),
    );
    gh.lazySingleton<_scanDomain.ScanEvidenceRepository>(
      () => _scanEvidence.DriftScanEvidenceRepository(gh<_i951.AppDatabase>()),
    );
    gh.factory<_i970.ScanAndEnqueueUseCase>(
      () => _i970.ScanAndEnqueueUseCase(
        gh<_i543.LocalDirectoryScanner>(),
        gh<_i854.IJobQueueRepository>(),
        gh<_i412.AppLogger>(),
        gh<_scanDomain.ScanEvidenceRepository>(),
      ),
    );
    gh.lazySingleton<_i513.IMetadataProviderPlugin>(
      () => _i643.AcoustIdPlugin(
        gh<_i1032.ProviderHttpClient>(),
        gh<_i185.ProviderSecrets>(),
      ),
      instanceName: 'acoustid',
    );
    gh.factory<_i83.AnalyzeAudioIntegrityUseCase>(
      () => _i83.AnalyzeAudioIntegrityUseCase(
        gh<_i294.IMusicLibraryRepository>(),
        gh<_i112.IIntegrityRepository>(),
        gh<_i412.AppLogger>(),
      ),
    );
    gh.factory<_i806.DetectDuplicatesUseCase>(
      () => _i806.DetectDuplicatesUseCase(
        gh<_i294.IMusicLibraryRepository>(),
        gh<_i112.IIntegrityRepository>(),
        gh<_i412.AppLogger>(),
      ),
    );
    gh.factory<_i365.JobExecutor>(
      () => _i365.JobExecutor(
        gh<_i854.IJobQueueRepository>(),
        gh<_i412.AppLogger>(),
        gh<_i294.IMusicLibraryRepository>(),
        gh<_i280.ExecuteUndoUseCase>(),
        gh<_i83.AnalyzeAudioIntegrityUseCase>(),
        gh<_i806.DetectDuplicatesUseCase>(),
        gh<_i842.ITagEditorRepository>(),
        gh<_i89.JobConcurrencyController>(),
        _i472.FileOperationJournal(gh<_i951.AppDatabase>()),
        gh<_scanDomain.ScanEvidenceRepository>(),
      ),
    );
    gh.lazySingleton<_i405.MetadataPluginRegistry>(
      () => _i405.MetadataPluginRegistry(
        gh<_i513.IMetadataProviderPlugin>(instanceName: 'musicbrainz'),
        gh<_i513.IMetadataProviderPlugin>(instanceName: 'acoustid'),
      ),
    );
    gh.factory<_i1054.HandleCorruptedFileUseCase>(
      () => _i1054.HandleCorruptedFileUseCase(
        gh<_i112.IIntegrityRepository>(),
        gh<_i854.IJobQueueRepository>(),
        gh<_i412.AppLogger>(),
      ),
    );
    gh.factory<_i993.EnrichMetadataUseCase>(
      () => _i993.EnrichMetadataUseCase(
        gh<_i294.IMusicLibraryRepository>(),
        gh<_i405.MetadataPluginRegistry>(),
        gh<_i854.IJobQueueRepository>(),
        gh<_i412.AppLogger>(),
        gh<_i486.MetadataCleaningService>(),
      ),
    );
    return this;
  }
}
