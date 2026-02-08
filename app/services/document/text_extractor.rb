# frozen_string_literal: true

require "pdf/reader"

module Document
  class TextExtractor
    class MissingInput < StandardError; end

    def self.extract(params)
      new(params).extract
    end

    def initialize(params)
      @params = params
    end

    def extract
      if @params[:text].present?
        @params[:text].to_s
      elsif @params[:document].present?
        extract_from_file(@params[:document])
      else
        raise MissingInput, "Provide a document upload or text payload."
      end
    end

    private

    def extract_from_file(file)
      if pdf?(file)
        read_pdf(file)
      else
        read_text(file)
      end
    end

    def pdf?(file)
      content_type = file.respond_to?(:content_type) ? file.content_type.to_s : ""
      filename = file.respond_to?(:original_filename) ? file.original_filename.to_s : file.to_s

      content_type.include?("pdf") || filename.downcase.end_with?(".pdf")
    end

    def read_pdf(file)
      path = if file.respond_to?(:path)
        file.path
      elsif file.respond_to?(:tempfile)
        file.tempfile.path
      else
        file
      end

      reader = PDF::Reader.new(path)
      reader.pages.map(&:text).join("\n")
    end

    def read_text(file)
      if file.respond_to?(:read)
        file.rewind if file.respond_to?(:rewind)
        file.read
      else
        File.read(file.to_s)
      end
    end
  end
end
