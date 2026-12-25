#!/usr/bin/env ruby
# frozen_string_literal: true

require "net/http"
require "uri"
require "json"
require "fileutils"

class GlobalDatasetGenerator
  ISO_3166_2_URL = "https://raw.githubusercontent.com/olahol/iso-3166-2.json/master/iso-3166-2.json"

  COUNTRY_LANGUAGES = {
    "BR" => { lang: "pt", dict_url: "https://raw.githubusercontent.com/pythonprobr/palavras/master/palavras.txt", encoding: "UTF-8", fallback_tpl: "Palavra verificada no dicionario portugues (%s) formada por siglas de estados do Brasil." },
    "US" => { lang: "en", dict_url: "https://raw.githubusercontent.com/dwyl/english-words/master/words_alpha.txt", encoding: "UTF-8", fallback_tpl: "Verified English dictionary word (%s) formed from US state abbreviations." },
    "CA" => { lang: "en", dict_url: "https://raw.githubusercontent.com/dwyl/english-words/master/words_alpha.txt", encoding: "UTF-8", fallback_tpl: "Verified English dictionary word (%s) formed from Canadian province/territory codes." },
    "DE" => { lang: "de", dict_url: "https://raw.githubusercontent.com/hermitdave/FrequencyWords/master/content/2018/de/de_50k.txt", encoding: "UTF-8", fallback_tpl: "Verifiziertes deutsches Worterbuchwort (%s) aus ISO-3166-2-Landercodes." },
    "ES" => { lang: "es", dict_url: "https://raw.githubusercontent.com/hermitdave/FrequencyWords/master/content/2018/es/es_50k.txt", encoding: "UTF-8", fallback_tpl: "Palabra verificada en el diccionario espanol (%s) formada por codigos provinciales." },
    "FR" => { lang: "fr", dict_url: "https://raw.githubusercontent.com/hermitdave/FrequencyWords/master/content/2018/fr/fr_50k.txt", encoding: "UTF-8", fallback_tpl: "Mot verifie du dictionnaire francais (%s) forme a partir des codes regionaux." },
    "IT" => { lang: "it", dict_url: "https://raw.githubusercontent.com/hermitdave/FrequencyWords/master/content/2018/it/it_50k.txt", encoding: "UTF-8", fallback_tpl: "Parola verificata nel dizionario italiano (%s) formata dalle sigle delle province." },
    "AU" => { lang: "en", dict_url: "https://raw.githubusercontent.com/dwyl/english-words/master/words_alpha.txt", encoding: "UTF-8", fallback_tpl: "Verified English dictionary word (%s) formed from Australian state/territory codes." },
    "AR" => { lang: "es", dict_url: "https://raw.githubusercontent.com/hermitdave/FrequencyWords/master/content/2018/es/es_50k.txt", encoding: "UTF-8", fallback_tpl: "Palabra verificada en el diccionario espanol (%s) formada por siglas de provincias argentinas." },
    "MX" => { lang: "es", dict_url: "https://raw.githubusercontent.com/hermitdave/FrequencyWords/master/content/2018/es/es_50k.txt", encoding: "UTF-8", fallback_tpl: "Palabra verificada en el diccionario espanol (%s) formada por codigos de estados mexicanos." },
    "CO" => { lang: "es", dict_url: "https://raw.githubusercontent.com/hermitdave/FrequencyWords/master/content/2018/es/es_50k.txt", encoding: "UTF-8", fallback_tpl: "Palabra verificada en el diccionario espanol (%s) formada por codigos departamentales." },
    "VE" => { lang: "es", dict_url: "https://raw.githubusercontent.com/hermitdave/FrequencyWords/master/content/2018/es/es_50k.txt", encoding: "UTF-8", fallback_tpl: "Palabra verificada en el diccionario espanol (%s) formada por codigos estatales." },
    "PE" => { lang: "es", dict_url: "https://raw.githubusercontent.com/hermitdave/FrequencyWords/master/content/2018/es/es_50k.txt", encoding: "UTF-8", fallback_tpl: "Palabra verificada en el diccionario espanol (%s) formada por codigos regionales." },
    "NL" => { lang: "nl", dict_url: "https://raw.githubusercontent.com/hermitdave/FrequencyWords/master/content/2018/nl/nl_50k.txt", encoding: "UTF-8", fallback_tpl: "Geverifieerd Nederlands woordenboekwoord (%s) gevormd uit provinciekodes." },
    "PL" => { lang: "pl", dict_url: "https://raw.githubusercontent.com/hermitdave/FrequencyWords/master/content/2018/pl/pl_50k.txt", encoding: "UTF-8", fallback_tpl: "Zweryfikowane polskie slowo slownikowe (%s) utworzone z kodow wojewodztw." },
    "RO" => { lang: "ro", dict_url: "https://raw.githubusercontent.com/hermitdave/FrequencyWords/master/content/2018/ro/ro_50k.txt", encoding: "UTF-8", fallback_tpl: "Cuvant verificat in dictionarul roman (%s) format din codurile judetelor." },
    "ID" => { lang: "id", dict_url: "https://raw.githubusercontent.com/hermitdave/FrequencyWords/master/content/2018/id/id_50k.txt", encoding: "UTF-8", fallback_tpl: "Kata kamus bahasa Indonesia terverifikasi (%s) dari kode provinsi." },
    "PH" => { lang: "en", dict_url: "https://raw.githubusercontent.com/dwyl/english-words/master/words_alpha.txt", encoding: "UTF-8", fallback_tpl: "Verified English dictionary word (%s) formed from Philippine province codes." },
    "IN" => { lang: "en", dict_url: "https://raw.githubusercontent.com/dwyl/english-words/master/words_alpha.txt", encoding: "UTF-8", fallback_tpl: "Verified English dictionary word (%s) formed from Indian state/territory codes." },
    "ZA" => { lang: "en", dict_url: "https://raw.githubusercontent.com/dwyl/english-words/master/words_alpha.txt", encoding: "UTF-8", fallback_tpl: "Verified English dictionary word (%s) formed from South African province codes." }
  }.freeze

  # Fetches ISO 3166-2 subdivisions and builds dense localized JSON datasets for configured countries.
  def self.run(output_dir: File.expand_path("../data", __dir__), max_segments: 4, limit_per_country: 40)
    FileUtils.mkdir_p(output_dir)
    iso_data = JSON.parse(fetch_text(ISO_3166_2_URL))
    dict_cache = {}

    COUNTRY_LANGUAGES.each do |country_code, cfg|
      country_info = iso_data[country_code]
      next unless country_info

      subdivisions = extract_subdivisions(country_code, country_info["divisions"])
      next if subdivisions.size < 2

      dict_cache[cfg[:dict_url]] ||= load_word_list(cfg[:dict_url], cfg[:encoding])
      dictionary = dict_cache[cfg[:dict_url]]

      entries = find_valid_entries(country_code, cfg, subdivisions, dictionary, max_segments, limit_per_country)
      next if entries.empty?

      payload = { country: country_code, language: cfg[:lang], entries: entries }
      File.write(File.join(output_dir, "#{country_code.downcase}.json"), JSON.pretty_generate(payload))
      puts "[#{country_code}] Generated #{entries.size} localized lexical entries (#{cfg[:lang]})."
    end
  end

  # Extracts alphabetic 2-to-3 letter subdivision suffixes from ISO 3166-2 codes.
  def self.extract_subdivisions(country_code, divisions)
    divisions.each_with_object([]) do |(full_code, name), acc|
      suffix = full_code.sub("#{country_code}-", "").upcase
      next unless suffix.match?(/\A[A-Z]{2,3}\z/)

      acc << { code: suffix, name: name }
    end
  end

  # Downloads and normalizes words from plain-text wordlists or frequency lists into an uppercase lookup map.
  def self.load_word_list(url, encoding)
    raw = fetch_text(url).force_encoding(encoding).encode("UTF-8", invalid: :replace, undef: :replace)
    raw.each_line.each_with_object({}) do |line, map|
      word = line.split(/\s+/).first.to_s.strip
      next unless word.match?(/\A[[:alpha:]]{4,12}\z/)

      normalized = strip_accents(word).upcase
      map[normalized] ||= word.downcase
    end
  end

  # Permutes subdivision codes up to max_segments and retrieves localized definitions.
  def self.find_valid_entries(country_code, cfg, subdivisions, dictionary, max_segments, limit)
    results = []
    seen_words = {}
    api_attempts = 0
    lang = cfg[:lang]
    effective_max = subdivisions.size <= 14 ? [max_segments, 4].max : [max_segments, 3].min

    (2..effective_max).each do |size|
      subdivisions.permutation(size) do |combo|
        candidate = combo.map { |s| s[:code] }.join
        next if seen_words[candidate]

        original_word = dictionary[candidate]
        next unless original_word

        seen_words[candidate] = true
        meaning = nil
        if api_attempts < 10
          api_attempts += 1
          meaning = fetch_wiktionary_meaning(lang, original_word)
        end
        meaning = format(cfg[:fallback_tpl], original_word) if meaning.nil? || meaning.empty?

        results << { word: candidate, meaning: meaning, segments: combo }
        return results if results.size >= limit
      end
    end
    results
  end

  # Queries the local Wiktionary REST API with strict 3-second timeouts.
  def self.fetch_wiktionary_meaning(lang, word)
    uri = URI("https://#{lang}.wiktionary.org/api/rest_v1/page/definition/#{URI.encode_www_form_component(word)}")
    req = Net::HTTP::Get.new(uri)
    req["User-Agent"] = "SubdivisionLexiconBot/0.1 (https://github.com/jeanpmodev/subdivision_lexicon)"

    res = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true, open_timeout: 3, read_timeout: 3) do |http|
      http.request(req)
    end
    return nil unless res.is_a?(Net::HTTPSuccess)

    data = JSON.parse(res.body)
    first_def = data.dig(lang, 0, "definitions", 0, "definition").to_s
    first_def.gsub(/<[^>]*>/, "").strip
  rescue StandardError
    nil
  end

  # Strips diacritical marks from Latin characters for pure alphabetic matching.
  def self.strip_accents(str)
    str.unicode_normalize(:nfd).gsub(/\p{Mn}/, "")
  end

  # Performs an HTTP GET request with strict timeouts and redirect handling.
  def self.fetch_text(url, limit = 5)
    raise "Too many redirects" if limit.zero?

    uri = URI(url)
    res = Net::HTTP.start(uri.hostname, uri.port, use_ssl: uri.scheme == "https", open_timeout: 5, read_timeout: 12) do |http|
      http.request(Net::HTTP::Get.new(uri))
    end
    res.is_a?(Net::HTTPRedirection) ? fetch_text(res["location"], limit - 1) : res.body
  end
end

GlobalDatasetGenerator.run if __FILE__ == $PROGRAM_NAME
