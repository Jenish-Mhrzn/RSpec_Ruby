require "net/http"
require "uri"
require "csv"
require "nokogiri"

class Quote
  attr_reader :text, :author, :tags

  def initialize(text:, author:, tags: [])
    @text = text
    @author = author
    @tags = tags
  end

  def to_row
    [text, author, tags.join(", ")]
  end
end

class QuoteScraper
  BASE_URL = "https://quotes.toscrape.com/".freeze
  CSV_HEADERS = %w[quote author tags].freeze

  attr_reader :quotes

  def initialize(base_url: BASE_URL)
    @base_url = base_url
    @quotes = []
  end

  def scrape
    url = @base_url
    while url
      document = Nokogiri::HTML(fetch(url))
      @quotes.concat(parse_quotes(document))
      url = next_page_url(document, url)
    end
    @quotes
  end

  def save_to_csv(path)
    CSV.open(path, "w") do |csv|
      csv << CSV_HEADERS
      @quotes.each { |quote| csv << quote.to_row }
    end
    path
  end

  def parse_quotes(document)
    document.css("div.quote").map do |node|
      Quote.new(
        text: node.at_css("span.text").text.strip,
        author: node.at_css("small.author").text.strip,
        tags: node.css("a.tag").map { |tag| tag.text.strip }
      )
    end
  end

  def next_page_url(document, current_url)
    link = document.at_css("li.next a")
    return nil unless link

    URI.join(current_url, link["href"]).to_s
  end

  def fetch(url)
    response = Net::HTTP.get_response(URI(url))
    raise "Failed to fetch #{url}: #{response.code}" unless response.is_a?(Net::HTTPSuccess)

    response.body
  end
end

if __FILE__ == $PROGRAM_NAME
  scraper = QuoteScraper.new
  scraper.scrape
  scraper.save_to_csv("quotes.csv")
  puts "Saved #{scraper.quotes.size} quotes to quotes.csv"
end