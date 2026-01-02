/** @type {import('jest').Config} */
module.exports = {
  displayName: "fable-node",
  preset: "ts-jest/presets/default-esm",
  testEnvironment: "node",
  // Run Jest from the fable folder; rootDir is the folder containing this config
  rootDir: ".",
  testMatch: ["<rootDir>/src/node/**/*.test.ts"],
  moduleFileExtensions: ["ts", "js", "json"],
  transform: {
    "^.+\\.(ts|tsx)$": [
      "ts-jest",
      {
        tsconfig: "<rootDir>/tsconfig.jest.json",
        useESM: true,
      },
    ],
  },
  extensionsToTreatAsEsm: [".ts"],
};
