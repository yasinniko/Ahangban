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

import '../bootstrap/bootstrap.dart' as _i944;
import '../core/logging/app_logger.dart' as _i412;
import '../db/app_database.dart' as _i951;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    gh.lazySingleton<_i951.AppDatabase>(() => _i951.AppDatabase());
    gh.lazySingleton<_i412.AppLogger>(() => _i412.AppLoggerImpl());
    gh.factory<_i944.BootstrapUseCase>(
      () => _i944.BootstrapUseCase(
        gh<_i412.AppLogger>(),
        gh<_i951.AppDatabase>(),
      ),
    );
    return this;
  }
}
