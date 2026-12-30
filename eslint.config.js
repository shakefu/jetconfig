const js = require('@eslint/js');
const globals = require('globals');

module.exports = [
    js.configs.recommended,
    {
        files: ['*.js', 'test/*.js'],
        languageOptions: {
            ecmaVersion: 2022,
            sourceType: 'commonjs',
            globals: Object.assign({}, globals.node),
        },
        rules: {
            'max-len': ['error', {code: 80, ignoreUrls: true}],
            'new-cap': 'error',
            'no-caller': 'error',
            'no-empty': ['error', {allowEmptyCatch: true}],
            'no-new': 'error',
            'no-unused-vars': ['error', {
                args: 'after-used',
                caughtErrors: 'none',
            }],
            'no-use-before-define': ['error', {
                functions: false,
                classes: true,
                variables: true,
            }],
        },
    },
    {
        files: ['test/*.js'],
        languageOptions: {
            globals: Object.assign({}, globals.node, globals.mocha),
        },
        rules: {
            'no-new': 'off',
            'no-unused-expressions': 'off',
        },
    },
];
