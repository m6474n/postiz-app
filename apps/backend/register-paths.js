const tsConfigPaths = require('tsconfig-paths');
const path = require('path');

const distDir = path.resolve(__dirname, 'dist');

tsConfigPaths.register({
  baseUrl: distDir,
  paths: {
    '@gitroom/backend/*': ['apps/backend/src/*'],
    '@gitroom/helpers/*': ['libraries/helpers/src/*'],
    '@gitroom/nestjs-libraries/*': ['libraries/nestjs-libraries/src/*'],
  },
});
