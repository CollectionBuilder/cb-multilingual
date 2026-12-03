# frozen_string_literal: true

#########
#
# CollectionBuilder multilingual helper
#
# Lets one repository build the same collection in several interface languages,
# one build per language. List the languages in _config.yml; the first one is
# built at the site's root, the others at /<code>/:
#
#   lang: en
#   languages:
#     - code: en
#       label: English
#     - code: ja
#       label: 日本語
#
# and build them all with `bundle exec rake multilingual` (rakelib/multilingual.rake).
# Runs right after Jekyll reads the site, before any page is generated or rendered:
#
# 1. Language links: gives each entry of `languages` its `baseurl` in this build,
#    for the language switch (_includes/lang-switch.html) and the hreflang links
#    in _includes/head/head.html.
#
# 2. Page variants: a page whose front matter has `lang:` is kept only when it
#    matches site.lang, and then replaces the page without `lang:` at the same URL.
#    So pages/about.md (default) + pages/about.ja.md (lang: ja, same permalink)
#    gives the Japanese text in the Japanese build and the default text otherwise.
#    The variant inherits the default page's front matter; keys it sets win.
#
# 3. Config labels: _data/config-*.csv hold labels in the site's first language.
#    _data/locale/<lang>.yml can override them under `config_labels`, keyed by the
#    CSV's `field` column (`stub` for config-nav). A plain string sets display_name;
#    a hash sets any columns (display_name, facet_name, sort_name):
#
#      config_labels:
#        config-nav:
#          /browse.html: 一覧
#        config-browse:
#          date: { facet_name: 年代 }
#
#    Templates keep reading f.display_name etc. unchanged.
#
#########

module CollectionBuilderMultilingual
  KEY_COLUMN = { 'config-nav' => 'stub' }.freeze

  def self.language_links(site)
    languages = site.config['languages']
    return unless languages.is_a?(Array) && !languages.empty?

    default = languages.first['code'].to_s
    lang = (site.config['lang'] || default).to_s
    baseurl = site.config['baseurl'].to_s.chomp('/')
    root = lang == default ? baseurl : baseurl.delete_suffix("/#{lang}")
    languages.each do |l|
      code = l['code'].to_s
      l['baseurl'] = code == default ? root : "#{root}/#{code}"
    end
  end

  def self.select_page_variants(site)
    lang = site.config['lang'].to_s
    return unless site.pages.any? { |p| p.data['lang'] }

    # drop variants for other languages
    site.pages.reject! { |p| p.data['lang'] && p.data['lang'].to_s != lang }
    # a variant for this language replaces the default page at the same URL,
    # inheriting its front matter (layout, item lists, options), so the
    # variant only needs permalink, lang and the keys it translates
    defaults = site.pages.select { |p| p.data['lang'].nil? }.group_by(&:url)
    site.pages.select { |p| p.data['lang'] }.each do |v|
      base = defaults.fetch(v.url, []).first
      next unless base

      v.data.replace(base.data.merge(v.data))
      site.pages.delete(base)
    end
  end

  def self.apply_config_labels(site)
    lang = site.config['lang'].to_s
    labels = site.data.dig('locale', lang, 'config_labels')
    return unless labels.is_a?(Hash)

    labels.each do |csv, overrides|
      rows = site.data[csv]
      next unless rows.is_a?(Array) && overrides.is_a?(Hash)

      key = KEY_COLUMN.fetch(csv, 'field')
      rows.each do |row|
        o = overrides[row[key].to_s]
        next if o.nil?

        o = { 'display_name' => o } unless o.is_a?(Hash)
        # nav dropdown children point at their parent's display_name
        if csv == 'config-nav' && o['display_name'] && row['display_name']
          old = row['display_name']
          rows.each { |r| r['dropdown_parent'] = o['display_name'] if r['dropdown_parent'] == old }
        end
        o.each { |col, val| row[col] = val }
      end
    end
  end
end

Jekyll::Hooks.register :site, :post_read do |site|
  CollectionBuilderMultilingual.language_links(site)
  CollectionBuilderMultilingual.select_page_variants(site)
  CollectionBuilderMultilingual.apply_config_labels(site)
end
