import { ConfigPlugin, withXcodeProject } from 'expo/config-plugins';
import { type EMSOptions } from '../withEmarsysPlugin';

const NOTIFICATION_SERVICE_TARGET = 'NotificationService';
const NOTIFICATION_SERVICE_FILES = [
  'NotificationService.swift',
  'NotificationService-Info.plist'
];
const EMARSYS_SDK_PACKAGE_URL = 'https://github.com/emartech/ios-emarsys-sdk.git';
const EMARSYS_SDK_PACKAGE_COMMENT = 'XCRemoteSwiftPackageReference "ios-emarsys-sdk"';
const EMARSYS_SDK_MINIMUM_VERSION = '3.11.0';
const NOTIFICATION_SERVICE_PRODUCT = 'EmarsysNotificationExtensionLibrary';

export const withEmarsysXcodeProject: ConfigPlugin<EMSOptions> = (config, _options) =>
  withXcodeProject(config, (config) => {
    // Notification Service Extension
    if (config.modResults.pbxGroupByName(NOTIFICATION_SERVICE_TARGET)) {
      return config;
    }

    // Initialize project objects
    const objects = config.modResults.hash.project.objects;
    objects['PBXTargetDependency'] = objects['PBXTargetDependency'] || {};
    objects['PBXContainerItemProxy'] = objects['PBXContainerItemProxy'] || {};

    // Add target
    const target = config.modResults.addTarget(
      NOTIFICATION_SERVICE_TARGET,
      'app_extension',
      NOTIFICATION_SERVICE_TARGET,
      `${config.ios?.bundleIdentifier}.${NOTIFICATION_SERVICE_TARGET}`,
    );

    // Add PBX group
    const pbxGroup = config.modResults.addPbxGroup(
      NOTIFICATION_SERVICE_FILES,
      NOTIFICATION_SERVICE_TARGET,
      NOTIFICATION_SERVICE_TARGET,
    );
    const groups = config.modResults.hash.project.objects['PBXGroup'];
    for (const key of Object.keys(groups)) {
      if (typeof groups[key] === 'object' && groups[key].name === undefined && groups[key].path === undefined) {
        config.modResults.addToPbxGroup(pbxGroup.uuid, key);
      }
    };

    // Add build phase
    config.modResults.addBuildPhase(
      ['NotificationService.swift',],
      'PBXSourcesBuildPhase',
      'Sources',
      target.uuid
    );

    // Link the Emarsys SDK Swift package
    addNotificationServicePackage(config.modResults, target.uuid);

    // Set build settings
    const configurations = config.modResults.hash.project.objects['XCBuildConfiguration'];
    let existingBuildSettings;
    for (const key of Object.keys(configurations)) {
      const buildSettings = configurations[key].buildSettings;
      if (buildSettings && buildSettings.PRODUCT_NAME && buildSettings.PRODUCT_NAME !== `"${NOTIFICATION_SERVICE_TARGET}"`) {
        existingBuildSettings = buildSettings;
        break;
      }
    }
    if (existingBuildSettings) {
      const settingsToCopy = [
        'CURRENT_PROJECT_VERSION', 'MARKETING_VERSION',
        'IPHONEOS_DEPLOYMENT_TARGET', 'SWIFT_VERSION', 'TARGETED_DEVICE_FAMILY',
        'DEVELOPMENT_TEAM', 'PROVISIONING_PROFILE_SPECIFIER',
        'CODE_SIGN_STYLE', 'CODE_SIGN_IDENTITY', 'OTHER_CODE_SIGN_FLAGS'
      ]
      for (const key of Object.keys(configurations)) {
        const buildSettings = configurations[key].buildSettings;
        if (buildSettings && buildSettings.PRODUCT_NAME === `"${NOTIFICATION_SERVICE_TARGET}"`) {
          for (const setting of settingsToCopy) {
            if (existingBuildSettings[setting]) { buildSettings[setting] = existingBuildSettings[setting] };
          }
        }
      }
    }

    return config;
  });

// The `xcode` library has no Swift Package Manager API, so the objects are written directly.
const addNotificationServicePackage = (project: any, targetUuid: string) => {
  const objects = project.hash.project.objects;
  objects['XCRemoteSwiftPackageReference'] = objects['XCRemoteSwiftPackageReference'] || {};
  objects['XCSwiftPackageProductDependency'] = objects['XCSwiftPackageProductDependency'] || {};
  objects['PBXBuildFile'] = objects['PBXBuildFile'] || {};

  const packages = objects['XCRemoteSwiftPackageReference'];
  let packageUuid = Object.keys(packages).find(
    (key) => !key.endsWith('_comment') && String(packages[key].repositoryURL).replace(/"/g, '') === EMARSYS_SDK_PACKAGE_URL
  );
  if (!packageUuid) {
    packageUuid = project.generateUuid() as string;
    packages[packageUuid] = {
      isa: 'XCRemoteSwiftPackageReference',
      repositoryURL: `"${EMARSYS_SDK_PACKAGE_URL}"`,
      requirement: {
        kind: 'upToNextMinorVersion',
        minimumVersion: EMARSYS_SDK_MINIMUM_VERSION,
      },
    };
    packages[`${packageUuid}_comment`] = EMARSYS_SDK_PACKAGE_COMMENT;

    const pbxProject = project.getFirstProject().firstProject;
    pbxProject.packageReferences = pbxProject.packageReferences || [];
    pbxProject.packageReferences.push({ value: packageUuid, comment: EMARSYS_SDK_PACKAGE_COMMENT });
  }

  const productUuid = project.generateUuid() as string;
  objects['XCSwiftPackageProductDependency'][productUuid] = {
    isa: 'XCSwiftPackageProductDependency',
    package: packageUuid,
    package_comment: EMARSYS_SDK_PACKAGE_COMMENT,
    productName: NOTIFICATION_SERVICE_PRODUCT,
  };
  objects['XCSwiftPackageProductDependency'][`${productUuid}_comment`] = NOTIFICATION_SERVICE_PRODUCT;

  const nativeTarget = project.pbxNativeTargetSection()[targetUuid];
  nativeTarget.packageProductDependencies = nativeTarget.packageProductDependencies || [];
  nativeTarget.packageProductDependencies.push({ value: productUuid, comment: NOTIFICATION_SERVICE_PRODUCT });

  const buildFileUuid = project.generateUuid() as string;
  const buildFileComment = `${NOTIFICATION_SERVICE_PRODUCT} in Frameworks`;
  objects['PBXBuildFile'][buildFileUuid] = {
    isa: 'PBXBuildFile',
    productRef: productUuid,
    productRef_comment: NOTIFICATION_SERVICE_PRODUCT,
  };
  objects['PBXBuildFile'][`${buildFileUuid}_comment`] = buildFileComment;

  const frameworksPhase = project.addBuildPhase([], 'PBXFrameworksBuildPhase', 'Frameworks', targetUuid);
  frameworksPhase.buildPhase.files.push({ value: buildFileUuid, comment: buildFileComment });
};
