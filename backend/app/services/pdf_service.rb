# frozen_string_literal: true

require 'net/http'

# Converts a self-contained HTML document to PDF using the Gotenberg API
class PdfService
    class ConversionError < StandardError; end

    # Page option settings to approximately retain prior PDF generator layout
    PAGE_OPTIONS = {
        'paperWidth' => '210mm',
        'paperHeight' => '297mm',
        'marginTop' => '10mm',
        'marginBottom' => '10mm',
        'marginLeft' => '0',
        'marginRight' => '0',
        'scale' => '0.895',
        'printBackground' => 'true'
    }.freeze

    # UTF-8 byte order mark ensures the HTML is interpreted with the correct encoding
    UTF8_BOM = "\uFEFF"

    def self.from_html(html)
        uri = URI.join(Rails.application.config.gotenberg_url, '/forms/chromium/convert/html')
        document = StringIO.new(UTF8_BOM + html.to_s)
        request = Net::HTTP::Post.new(uri)
        request.set_form(
            PAGE_OPTIONS.to_a + [['files', document, { filename: 'index.html', content_type: 'text/html' }]],
            'multipart/form-data'
        )

        response =
            Net::HTTP.start(uri.host, uri.port, open_timeout: 5, read_timeout: 60) do |http|
                http.request(request)
            end
        unless response.is_a?(Net::HTTPSuccess)
            raise ConversionError,
                  "PDF conversion failed (Gotenberg returned #{response.code}): #{response.body.to_s.truncate(500)}"
        end

        response.body
    end
end
