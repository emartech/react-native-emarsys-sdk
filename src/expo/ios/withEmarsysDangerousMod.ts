import { ConfigPlugin, withDangerousMod } from 'expo/config-plugins';
import { type EMSOptions } from '../withEmarsysPlugin';

const NOTIFICATION_SERVICE_TARGET = 'NotificationService';
const NOTIFICATION_SERVICE_FILES = [
  'NotificationService.swift',
  'NotificationService-Info.plist'
];

export const withEmarsysDangerousMod: ConfigPlugin<EMSOptions> = (config, _options) =>
  withDangerousMod(config, [
    'ios',
    (config) => {
      const fs = require('fs');
      const path = require('path');
      const projectRoot = config.modRequest.projectRoot;

      // Notification Service Extension
      // Copy files
      let packageDir;
      try {
        packageDir = path.dirname(require.resolve('@emartech/react-native-emarsys-sdk/package.json'));
      // eslint-disable-next-line @typescript-eslint/no-unused-vars
      } catch (error) {
        // Fallback when require.resolve failed, e.g. in example project
        packageDir = `${projectRoot}/node_modules/@emartech/react-native-emarsys-sdk`;
      }
      const sourceDir = path.join(packageDir, 'ios', 'expo', NOTIFICATION_SERVICE_TARGET);
      const destDir = path.join(projectRoot, 'ios', NOTIFICATION_SERVICE_TARGET);
      if (!fs.existsSync(`${destDir}`)) {
        fs.mkdirSync(`${destDir}`);
      }
      for (const file of NOTIFICATION_SERVICE_FILES) {
        fs.copyFileSync(path.join(sourceDir, file), path.join(destDir, file));
      }

      return config;
    },
  ]);
