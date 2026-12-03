# frozen_string_literal: true

###############################################################################
# TASKS: multilingual, multilingual_serve
#
# Build the site once for each interface language listed under `languages:`
# in _config.yml (see docs/localization.md). The first language is built at
# the site's root, every other one at /<code>/:
#
#   _site/            first language (e.g. English)
#   _site/ja/         Japanese
#
# For each other language the build gets `lang: <code>`, `baseurl: <baseurl>/<code>`
# and, if it exists, the settings in _config.<code>.yml (e.g. a translated title).
# The language builds do not keep their own copy of objects/ (images, IIIF files)
# or assets/lib/ (JavaScript and CSS libraries): their pages point at the first
# build's, so each file is published once. Static IIIF manifests are likewise
# written only by the first build.
#
# Without `languages:` (or with one language) this is the same as `jekyll build`.
#
# Usage:
#   rake multilingual                 build into _site/ (set JEKYLL_ENV=production to publish)
#   rake multilingual[dir]            build into another folder
#   rake multilingual_serve           build with an empty baseurl and serve on http://localhost:4000/
#   rake multilingual_serve[4001]     another port
###############################################################################

require 'yaml'
require 'fileutils'
require 'tmpdir'

module MultilingualBuild
  TEXT_FILES = '**/*.{html,json,js,xml,csv,txt,css}'
  # folders every language build would otherwise copy: images and IIIF files, and
  # the JavaScript/CSS libraries (Bootstrap, Leaflet, ...)
  SHARED = %w[objects assets/lib].freeze

  module_function

  def config(extra = [])
    files = ['_config.yml', *extra]
    files.map { |f| YAML.safe_load_file(f, permitted_classes: [Date, Time]) || {} }
         .reduce({}) { |a, b| deep_merge(a, b) }
  end

  def deep_merge(a, b)
    a.merge(b) { |_k, x, y| x.is_a?(Hash) && y.is_a?(Hash) ? deep_merge(x, y) : y }
  end

  def jekyll_build(dest, configs)
    sh_args = ['bundle', 'exec', 'jekyll', 'build', '--config', configs.join(','), '-d', dest]
    puts sh_args.join(' ')
    system(*sh_args) || abort("jekyll build failed: #{configs.join(',')}")
  end

  # Builds every language into dest. overrides: settings for every build (e.g. url, baseurl for serving)
  def build(dest, overrides = {})
    base_configs = ['_config.yml']
    Dir.mktmpdir('cb-multilingual') do |tmp|
      if overrides.any?
        File.write(File.join(tmp, '_config.serve.yml'), overrides.to_yaml)
        base_configs << File.join(tmp, '_config.serve.yml')
      end
      site = config(base_configs[1..])
      languages = Array(site['languages']).map { |l| l['code'].to_s }.reject(&:empty?)
      first = languages.first || site['lang']

      first_configs = base_configs.dup
      if first
        File.write(File.join(tmp, "_config.lang-#{first}.yml"), { 'lang' => first }.to_yaml)
        first_configs << File.join(tmp, "_config.lang-#{first}.yml")
      end
      first_configs << "_config.#{first}.yml" if first && File.exist?("_config.#{first}.yml")
      jekyll_build(dest, first_configs)
      return if languages.size < 2

      base = site['baseurl'].to_s.chomp('/')
      languages.drop(1).each do |code|
        lang = { 'lang' => code, 'baseurl' => "#{base}/#{code}" }
        # Static IIIF: link to the manifests the first build wrote, write none
        lang['static_iiif'] = { 'manifests' => { 'base_url' => base.empty? ? '/' : base, 'write' => false } }
        f = File.join(tmp, "_config.lang-#{code}.yml")
        File.write(f, lang.to_yaml)
        configs = base_configs + [f]
        configs << "_config.#{code}.yml" if File.exist?("_config.#{code}.yml")
        out = File.join(dest, code)
        jekyll_build(out, configs)
        SHARED.each { |dir| share(out, dir, "#{base}/#{code}/#{dir}/", "#{base}/#{dir}/") }
      end
    end
  end

  # Drop a language build's copy of dir and point its files at the first build's
  def share(out, dir, from, to)
    FileUtils.rm_rf(File.join(out, dir))
    changed = 0
    Dir.glob(File.join(out, TEXT_FILES)).each do |f|
      s = File.read(f, encoding: 'UTF-8')
      next unless s.include?(from)

      File.write(f, s.gsub(from, to))
      changed += 1
    end
    puts "#{out}: #{dir}/ shared with the first language (#{changed} files rewritten)"
  end
end

desc 'Build the site once per language in _config.yml `languages:`'
task :multilingual, [:dest] do |_t, args|
  MultilingualBuild.build(args[:dest] || '_site')
end

desc 'Build all languages for local preview and serve them'
task :multilingual_serve, [:port] do |_t, args|
  require 'webrick'
  port = (args[:port] || 4000).to_i
  MultilingualBuild.build('_site', { 'url' => "http://localhost:#{port}", 'baseurl' => '' })
  puts "Serving _site on http://localhost:#{port}/ (Ctrl-C to stop)"
  server = WEBrick::HTTPServer.new(Port: port, DocumentRoot: '_site')
  trap('INT') { server.shutdown }
  server.start
end
