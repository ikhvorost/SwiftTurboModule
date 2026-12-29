const path = require('path');
const { getDefaultConfig } = require('@react-native/metro-config');

const config = getDefaultConfig(__dirname);

// Native-only directories: without watchman, Metro 0.80 (React Native 0.74) watches every directory
// and runs out of file descriptors. `ios/Packages/SwiftTurboModule` also links back to the repo root.
const ignoredDirs = ['ios/Pods', 'ios/Packages', 'ios/build', 'build', 'vendor'];
const escape = (dir) => path.resolve(__dirname, dir).replace(/[/\\.]/g, (c) => `\\${c}`);
config.resolver.blockList = new RegExp(`^(${ignoredDirs.map(escape).join('|')})(/.*)?$`);

module.exports = config;
