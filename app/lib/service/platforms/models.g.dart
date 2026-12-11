// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RegisteredPlatformsFileContent _$RegisteredPlatformsFileContentFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('RegisteredPlatformsFileContent', json, ($checkedConvert) {
  $checkKeys(json, allowedKeys: const ['platforms']);
  final val = RegisteredPlatformsFileContent(
    platforms: $checkedConvert(
      'platforms',
      (v) => (v as List<dynamic>)
          .map((e) => RegisteredPlatform.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$RegisteredPlatformsFileContentToJson(
  RegisteredPlatformsFileContent instance,
) => <String, dynamic>{
  'platforms': instance.platforms.map((e) => e.toJson()).toList(),
};

RegisteredPlatform _$RegisteredPlatformFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RegisteredPlatform', json, ($checkedConvert) {
      $checkKeys(
        json,
        allowedKeys: const ['platform', 'displayName', 'homepage', 'featured'],
      );
      final val = RegisteredPlatform(
        platform: $checkedConvert('platform', (v) => v as String),
        displayName: $checkedConvert('displayName', (v) => v as String),
        homepage: $checkedConvert('homepage', (v) => v as String),
        featured: $checkedConvert('featured', (v) => v as bool? ?? false),
      );
      return val;
    });

Map<String, dynamic> _$RegisteredPlatformToJson(RegisteredPlatform instance) =>
    <String, dynamic>{
      'platform': instance.platform,
      'displayName': instance.displayName,
      'homepage': instance.homepage,
      'featured': instance.featured,
    };
