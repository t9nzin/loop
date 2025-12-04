const { execSync } = require('child_process');

// Get the path to the sn_filterable gem
const snFilterableGemPath = execSync('bundle show sn_filterable', { encoding: 'utf-8' }).trim();

module.exports = {
  content: [
    './app/**/*.html.erb',
    './app/helpers/**/*.rb',
    './app/javascript/**/*.js',
    './app/components/**/*.{rb,erb}',
    snFilterableGemPath + '/app/**/*.{erb,rb}'
  ],
  theme: {
    extend: {},
  },
  plugins: [],
}
