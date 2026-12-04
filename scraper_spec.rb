require_relative "spec_helper"
require "tmpdir"

RSpec.describe QuoteScraper do
   let(:document) do
    <<~HTML
      <html>
        <body>
          <div class="quote">
            <span class="text">The world is beautiful.</span>
            <small class="author">Albert Einstein</small>
            <a class="tag">life</a>
            <a class="tag">inspiration</a>
          </div>
        </body>
      </html>
    HTML
  end
  let(:page_one) do
    <<~HTML
      <html><body>
        <div class="quote">
          <span class="text">"The world as we have created it is a process of our thinking."</span>
          <span>by <small class="author">Albert Einstein</small></span>
          <div class="tags">
            <a class="tag" href="/tag/change/">change</a>
            <a class="tag" href="/tag/thinking/">thinking</a>
          </div>
        </div>
        <ul class="pager"><li class="next"><a href="/page/2/">Next</a></li></ul>
      </body></html>
    HTML
  end

  let(:page_two) do
    <<~HTML
      <html><body>
        <div class="quote">
          <span class="text">"A day without sunshine is like, you know, night."</span>
          <span>by <small class="author">Steve Martin</small></span>
          <div class="tags"></div>
        </div>
      </body></html>
    HTML
  end

  subject(:scraper) { described_class.new(base_url: "https://quotes.toscrape.com/") }

  before do
    allow(scraper).to receive(:fetch).with("https://quotes.toscrape.com/").and_return(page_one)
    allow(scraper).to receive(:fetch).with("https://quotes.toscrape.com/page/2/").and_return(page_two)
  end

  describe "#parse_quotes" do
    it "extracts quote text, author and tags" do
      quote = scraper.parse_quotes(Nokogiri::HTML(page_one)).first

      expect(quote.text).to eq('"The world as we have created it is a process of our thinking."')
      expect(quote.author).to eq("Albert Einstein")
      expect(quote.tags).to eq(%w[change thinking])
    end

    it "returns empty tags when a quote has none" do
      quote = scraper.parse_quotes(Nokogiri::HTML(page_two)).first

      expect(quote.tags).to eq([])
    end
  end

  describe "#next_page_url" do
    it "builds the absolute URL of the next page" do
      url = scraper.next_page_url(Nokogiri::HTML(page_one), "https://quotes.toscrape.com/")

      expect(url).to eq("https://quotes.toscrape.com/page/2/")
    end

    it "returns nil on the last page" do
      expect(scraper.next_page_url(Nokogiri::HTML(page_two), "https://quotes.toscrape.com/page/2/")).to be_nil
    end
  end

  describe "#scrape" do
    # TODO
    it "fetch and extrat quotes" do
      allow(scraper).to receive(:fetch).and_return(document)
      scraper.scrape
      expect(scraper.quotes.length).to eq(1)
    end

    it 'fetch the correct url' do
      allow(scraper).to receive(:fetch).with("https://quotes.toscrape.com/").and_return(document)
      scraper.scrape
    end

    it 'stop when there is no next page' do
      allow(scraper).to receive(:fetch).once.and_return(document)
      scraper.scrape
    end

    it "scrape multiple quotes" do
      allow(scraper).to receive(:fetch).and_return(page_one, page_two)
      scraper.scrape
      expect(scraper.quotes.length).to eq(2)
    end
  end

  describe "#save_to_csv" do
    let(:csv_path) { "test_quotes.csv" }

        before do
            scraper.quotes << Quote.new(
            text: "Hello World",
            author: "John Doe",
            tags: %w[ruby testing]
            )

            scraper.quotes << Quote.new(
            text: "Learning is fun",
            author: "Jane Doe",
            tags: %w[learning]
            )
        end

        after do
            File.delete(csv_path) if File.exist?(csv_path)
        end

        it "creates a CSV file" do
            scraper.save_to_csv(csv_path)

            expect(File.exist?(csv_path)).to be true
        end

        it "writes CSV headers" do
            scraper.save_to_csv(csv_path)

            csv = CSV.read(csv_path)

            expect(csv.first).to eq(%w[quote author tags])
        end

        it "writes all quotes into the CSV file" do
            scraper.save_to_csv(csv_path)

            csv = CSV.read(csv_path)

            expect(csv.length).to eq(3)
        end

        it "writes correct quote data" do
            scraper.save_to_csv(csv_path)

            csv = CSV.read(csv_path)

            expect(csv[1]).to eq([
            "Hello World",
            "John Doe",
            "ruby, testing"
            ])
        end

        it "returns the CSV file path" do
            result = scraper.save_to_csv(csv_path)

            expect(result).to eq(csv_path)
        end

        it "saves only headers when there are no quotes" do
            scraper.quotes.clear

            scraper.save_to_csv(csv_path)

            csv = CSV.read(csv_path)

            expect(csv).to eq([%w[quote author tags]])
        end
    end
end

RSpec.describe Quote do
  it "converts itself to a CSV row" do
    quote = described_class.new(text: "Hello", author: "Someone", tags: %w[a b])

    expect(quote.to_row).to eq(["Hello", "Someone", "a, b"])
  end
end