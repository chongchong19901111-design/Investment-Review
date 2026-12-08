# frozen_string_literal: true

require "date"
require "yaml"

module InvestmentReview
  class ArticlePage < Jekyll::PageWithoutAFile
    def initialize(site, article)
      super(site, site.source, article["output_dir"], "index.md")
      self.content = article["content"]
      self.data = article.merge(
        "layout" => "article",
        "permalink" => "/#{article['output_dir']}/",
        "article_page" => true
      )
    end
  end

  class ArticleGenerator < Jekyll::Generator
    safe true
    priority :high

    def generate(site)
      source_dir = File.join(site.source, "articles")
      return unless Dir.exist?(source_dir)

      Dir.glob(File.join(source_dir, "**", "*.md")).sort.each do |path|
        article = article_data(site, source_dir, path)
        site.pages << ArticlePage.new(site, article)
      end
    end

    private

    def article_data(site, source_dir, path)
      relative = path.delete_prefix("#{source_dir}/")
      body, front_matter = split_front_matter(File.read(path, encoding: "UTF-8"))
      inferred_date, date_precision = infer_date(relative)
      title = front_matter["title"] || body[/^#\s+(.+)$/, 1]&.strip || File.basename(relative, ".md")
      date = normalize_date(front_matter["date"]) || inferred_date || File.mtime(path).to_date
      category = normalize_category(front_matter["category"], title, relative)
      output_dir = File.join("articles", relative.sub(/\.md\z/i, ""))

      {
        "title" => title,
        "date" => date,
        "date_precision" => front_matter["date_precision"] || date_precision,
        "category" => category,
        "description" => front_matter["description"] || first_paragraph(body),
        "output_dir" => output_dir,
        "source_path" => File.join("articles", relative),
        "content" => body,
        "canonical_url" => "#{site.config['url']}#{site.config['baseurl']}/#{output_dir}/"
      }
    end

    def split_front_matter(raw)
      return [raw, {}] unless raw.start_with?("---\n")

      parts = raw.split(/^---\s*$\n?/, 3)
      return [raw, {}] unless parts.length == 3

      metadata = YAML.safe_load(parts[1], permitted_classes: [Date, Time], aliases: true) || {}
      [parts[2], metadata]
    rescue Psych::SyntaxError => error
      Jekyll.logger.warn "Article metadata:", error.message
      [raw, {}]
    end

    def infer_date(relative)
      basename = File.basename(relative)
      if (match = basename.match(/(20\d{2})-(\d{2})-(\d{2})/))
        [Date.new(match[1].to_i, match[2].to_i, match[3].to_i), "day"]
      elsif (match = basename.match(/(20\d{2})-(\d{2})/))
        [Date.new(match[1].to_i, match[2].to_i, 1), "month"]
      else
        [nil, "day"]
      end
    rescue Date::Error
      [nil, "day"]
    end

    def normalize_date(value)
      return value.to_date if value.respond_to?(:to_date)
      return Date.parse(value.to_s) unless value.nil?
    rescue Date::Error
      nil
    end

    def normalize_category(value, title, relative)
      supplied = value.to_s.downcase
      return "monthly" if ["monthly", "月度复盘", "复盘"].include?(supplied)
      return "research" if ["research", "专题研究", "专题"].include?(supplied)

      "#{title} #{relative}".match?(/复盘|review|monthly/i) ? "monthly" : "research"
    end

    def first_paragraph(body)
      body.lines
          .map(&:strip)
          .reject { |line| line.empty? || line.start_with?("#", "-", "*", ">") }
          .first
          .to_s
          .gsub(/[*_`]/, "")[0, 150]
    end
  end
end

