# coding: utf-8
# frozen_string_literal: true

require "nkf"

RSpec.describe OAuth2::Client do
  subject(:instance) do
    described_class.new("abc", "def", {site: "https://api.example.com"}.merge(options)) do |builder|
      builder.adapter :test do |stub|
        stub.get("/success") { |_env| [200, {"Content-Type" => "text/awesome"}, "yay"] }
        stub.get("/reflect") { |env| [200, {}, env[:body]] }
        stub.post("/reflect") { |env| [200, {}, env[:body]] }
        stub.get("/unauthorized") { |_env| [401, {"Content-Type" => "application/json"}, JSON.dump(error: error_value, error_description: error_description_value)] }
        stub.get("/conflict") { |_env| [409, {"Content-Type" => "text/plain"}, "not authorized"] }
        stub.get("/redirect") { |_env| [302, {"Content-Type" => "text/plain", "location" => "/success"}, ""] }
        stub.get("/protocol_relative_redirect") { |_env| [302, {"Content-Type" => "text/plain", "location" => "//attacker.example/leak"}, ""] }
        stub.get("///attacker.example/leak") do |env|
          auth_header = env[:request_headers].detect { |key, _value| key.to_s.casecmp("Authorization").zero? }
          [200, {}, JSON.dump(auth: auth_header && auth_header[1], url: env[:url].to_s)]
        end
        stub.get("/absolute_cross_origin_redirect") { |_env| [302, {"Content-Type" => "text/plain", "location" => "https://attacker.example/leak"}, ""] }
        stub.get("/same_origin_absolute_redirect") { |_env| [302, {"Content-Type" => "text/plain", "location" => "https://api.example.com/leak"}, ""] }
        stub.get("/leak") do |env|
          auth_header = env[:request_headers].detect { |key, _value| key.to_s.casecmp("Authorization").zero? }
          [200, {}, JSON.dump(auth: auth_header && auth_header[1], marker: env[:request_headers]["X-Marker"], url: env[:url].to_s)]
        end
        stub.get("/redirect_no_loc") { |_env| [302, {"Content-Type" => "text/plain"}, ""] }
        stub.post("/redirect") { |_env| [303, {"Content-Type" => "text/plain", "location" => "/reflect_303"}, ""] }
        stub.get("/reflect_303") { |env| [200, {}, JSON.dump(body: env[:body], method: env[:method].to_s, url: env[:url].to_s)] }
        stub.post("/reflect_303") { |env| [599, {}, JSON.dump(body: env[:body], method: env[:method].to_s, url: env[:url].to_s)] }
        stub.get("/error") { |_env| [500, {"Content-Type" => "text/plain"}, "unknown error"] }
        stub.get("/unparsable_error") { |_env| [500, {"Content-Type" => "application/json"}, "unknown error"] }
        stub.get("/empty_get") { |_env| [204, {}, nil] }
        stub.get("/different_encoding") { |_env| [500, {"Content-Type" => "application/json"}, NKF.nkf("-We", JSON.dump(error: error_value, error_description: "∞"))] }
        stub.get("/ascii_8bit_encoding") { |_env| [500, {"Content-Type" => "application/json"}, JSON.dump(error: "invalid_request", error_description: "é").force_encoding("ASCII-8BIT")] }
        stub.get("/unhandled_status") { |_env| [600, {}, nil] }
        stub.post("/oauth/revoke") { |env| [200, {"Content-type" => "application/json"}, env[:body]] }
      end
    end
  end

  let!(:error_value) { "invalid_token" }
  let!(:error_description_value) { "bad bad token" }
  let(:options) { {} }

  describe "#initialize" do
    it "assigns id and secret" do
      expect(subject.id).to eq("abc")
      expect(subject.secret).to eq("def")
    end

    it "assigns site from the options hash" do
      expect(subject.site).to eq("https://api.example.com")
    end

    it "assigns Faraday::Connection#host" do
      expect(subject.connection.host).to eq("api.example.com")
    end

    it "leaves Faraday::Connection#ssl unset" do
      expect(subject.connection.ssl.to_hash).to be_empty
    end

    it "is able to pass a block to configure the connection" do
      builder = double("builder")

      allow(Faraday).to receive(:new).and_yield(builder)
      allow(builder).to receive(:response)

      expect(builder).to receive(:adapter).with(:test)

      described_class.new("abc", "def") do |client|
        client.adapter :test
      end.connection
    end

    it "defaults raise_errors to true" do
      expect(subject.options[:raise_errors]).to be true
    end

    it "allows true/false for raise_errors option" do
      client = described_class.new("abc", "def", site: "https://api.example.com", raise_errors: false)
      expect(client.options[:raise_errors]).to be false
      client = described_class.new("abc", "def", site: "https://api.example.com", raise_errors: true)
      expect(client.options[:raise_errors]).to be true
    end

    it "allows override of raise_errors option" do
      client = described_class.new("abc", "def", site: "https://api.example.com", raise_errors: true) do |builder|
        builder.adapter :test do |stub|
          stub.get("/notfound") { |_env| [404, {}, nil] }
        end
      end
      expect(client.options[:raise_errors]).to be true
      expect { client.request(:get, "/notfound") }.to raise_error(OAuth2::Error)
      response = client.request(:get, "/notfound", raise_errors: false)
      expect(response.status).to eq(404)
    end

    it "allows get/post for access_token_method option" do
      client = described_class.new("abc", "def", site: "https://api.example.com", access_token_method: :get)
      expect(client.options[:access_token_method]).to eq(:get)
      client = described_class.new("abc", "def", site: "https://api.example.com", access_token_method: :post)
      expect(client.options[:access_token_method]).to eq(:post)
    end

    it "does not mutate the opts hash argument" do
      opts = {site: "http://example.com/"}
      opts2 = opts.dup
      described_class.new "abc", "def", opts
      expect(opts).to eq(opts2)
    end

    it "raises exception if JSON is expected, but server returns invalid JSON" do
      client = instance
      expect { client.request(:get, "/unparsable_error") }.to raise_error(JSON::ParserError)
      response = client.request(:get, "/unparsable_error", raise_errors: false)
      expect(response.status).to eq(500)
    end
  end

  describe "#site=(val)" do
    subject(:site) { instance.site = new_site }

    let(:options) do
      {site: "https://example.com/blog"}
    end
    let(:new_site) { "https://example.com/sharpie" }

    it "sets site" do
      block_is_expected.to change(instance, :site).from("https://example.com/blog").to("https://example.com/sharpie")
    end

    context "with connection" do
      before do
        instance.connection
      end

      it "allows connection to reset with new url prefix" do
        block_is_expected.to change { instance.connection.url_prefix }.from(URI("https://example.com/blog")).to(URI("https://example.com/sharpie"))
      end
    end
  end

  %w[authorize token].each do |url_type|
    describe ":#{url_type}_url option" do
      it "defaults to a path of /oauth/#{url_type}" do
        expect(subject.send("#{url_type}_url")).to eq("https://api.example.com/oauth/#{url_type}")
      end

      it "is settable via the :#{url_type}_url option" do
        subject.options[:"#{url_type}_url"] = "/oauth/custom"
        expect(subject.send("#{url_type}_url")).to eq("https://api.example.com/oauth/custom")
      end

      it "allows a different host than the site" do
        subject.options[:"#{url_type}_url"] = "https://api.foo.com/oauth/custom"
        expect(subject.send("#{url_type}_url")).to eq("https://api.foo.com/oauth/custom")
      end

      context "when a URL with path is used in the site" do
        let(:options) do
          {site: "https://example.com/blog"}
        end

        it "generates an authorization URL relative to the site" do
          expect(subject.send("#{url_type}_url")).to eq("https://example.com/blog/oauth/#{url_type}")
        end
      end
    end
  end

  describe ":redirect_uri option" do
    let(:auth_code_params) do
      {
        "client_id" => "abc",
        "client_secret" => "def",
        "code" => "code",
        "grant_type" => "authorization_code",
      }
    end

    context "when blank" do
      it "there is no redirect_uri param added to authorization URL" do
        expect(subject.authorize_url("a" => "b")).to eq("https://api.example.com/oauth/authorize?a=b")
      end

      it "does not add the redirect_uri param to the auth_code token exchange request" do
        client = described_class.new("abc", "def", site: "https://api.example.com", auth_scheme: :request_body) do |builder|
          builder.adapter :test do |stub|
            stub.post("/oauth/token", auth_code_params) do
              [200, {"Content-Type" => "application/json"}, '{"access_token":"token"}']
            end
          end
        end
        expect(client.auth_code.get_token("code")).to be_a(OAuth2::AccessToken)
      end
    end

    context "when set" do
      before { subject.options[:redirect_uri] = "https://site.com/oauth/callback" }

      it "adds the redirect_uri param to authorization URL" do
        expect(subject.authorize_url("a" => "b")).to eq("https://api.example.com/oauth/authorize?a=b&redirect_uri=https%3A%2F%2Fsite.com%2Foauth%2Fcallback")
      end

      it "adds the redirect_uri param to the auth_code token exchange request" do
        client = described_class.new("abc", "def", redirect_uri: "https://site.com/oauth/callback", site: "https://api.example.com", auth_scheme: :request_body) do |builder|
          builder.adapter :test do |stub|
            stub.post("/oauth/token", auth_code_params.merge("redirect_uri" => "https://site.com/oauth/callback")) do
              [200, {"Content-Type" => "application/json"}, '{"access_token":"token"}']
            end
          end
        end
        expect(client.auth_code.get_token("code")).to be_a(OAuth2::AccessToken)
      end
    end

    describe "custom headers" do
      context "with string key headers" do
        it "adds the custom headers to request" do
          client = described_class.new("abc", "def", site: "https://api.example.com", auth_scheme: :request_body) do |builder|
            builder.adapter :test do |stub|
              stub.post("/oauth/token") do |env|
                expect(env.request_headers).to include("CustomHeader" => "CustomHeader")
                [200, {"Content-Type" => "application/json"}, '{"access_token":"token"}']
              end
            end
          end
          header_params = {"headers" => {"CustomHeader" => "CustomHeader"}}
          client.auth_code.get_token("code", header_params)
        end
      end

      context "with symbol key headers" do
        it "adds the custom headers to request" do
          client = described_class.new("abc", "def", site: "https://api.example.com", auth_scheme: :request_body) do |builder|
            builder.adapter :test do |stub|
              stub.post("/oauth/token") do |env|
                expect(env.request_headers).to include("CustomHeader" => "CustomHeader")
                [200, {"Content-Type" => "application/json"}, '{"access_token":"token"}']
              end
            end
          end
          header_params = {headers: {"CustomHeader" => "CustomHeader"}}
          client.auth_code.get_token("code", header_params)
        end
      end

      context "with string key custom headers and basic auth" do
        it "adds the custom headers to request" do
          client = described_class.new("abc", "def", site: "https://api.example.com") do |builder|
            builder.adapter :test do |stub|
              stub.post("/oauth/token") do |env|
                expect(env.request_headers).to include("CustomHeader" => "CustomHeader")
                [200, {"Content-Type" => "application/json"}, '{"access_token":"token"}']
              end
            end
          end
          header_params = {"headers" => {"CustomHeader" => "CustomHeader"}}
          client.auth_code.get_token("code", header_params)
        end
      end

      context "with symbol key custom headers and basic auth" do
        it "adds the custom headers to request" do
          client = described_class.new("abc", "def", site: "https://api.example.com") do |builder|
            builder.adapter :test do |stub|
              stub.post("/oauth/token") do |env|
                expect(env.request_headers).to include("CustomHeader" => "CustomHeader")
                [200, {"Content-Type" => "application/json"}, '{"access_token":"token"}']
              end
            end
          end
          header_params = {headers: {"CustomHeader" => "CustomHeader"}}
          client.auth_code.get_token("code", header_params)
        end
      end
    end
  end

  describe "#connection" do
    context "when debugging" do
      before do
        stub_const("OAuth2::OAUTH_DEBUG", debug_value)
      end

      context "when OAUTH_DEBUG=true" do
        let(:debug_value) { true }

        it "smoothly handles successive requests" do
          silence_all do
            # first request (always goes smoothly)
            subject.request(:get, "/success")
          end

          expect do
            # second request (used to throw Faraday::RackBuilder::StackLocked)
            subject.request(:get, "/success")
          end.not_to raise_error
        end

        it "prints useful non-sensitive request and response details to STDOUT" do
          printed = capture(:stdout) do
            subject.request(:get, "/success")
            subject.request(:get, "/reflect", body: "this is harmless")
          end
          expect(printed).to match "request: GET https://api.example.com/success"
          expect(printed).to match "response: Content-Type:"
          expect(printed).to match "response: yay"
          expect(printed).to match "request: this is harmless"
          expect(printed).to match "response: this is harmless"
        end

        it "redacts Authorization header values from STDOUT" do
          secret = "super-secret-token"

          printed = capture(:stdout) do
            subject.request(:get, "/success", headers: {"Authorization" => "Bearer #{secret}"})
          end

          expect(printed).to include("request: GET https://api.example.com/success")
          expect(printed).not_to include(secret)
          expect(printed).not_to include("Bearer #{secret}")
          expect(printed).to match(/FILTERED|REDACTED/)
        end

        it "redacts form-encoded secret fields from STDOUT" do
          printed = capture(:stdout) do
            subject.request(:post, "/reflect", body: "access_token=abc123&client_secret=shhh&grant_type=refresh_token")
          end

          expect(printed).not_to include("abc123")
          expect(printed).not_to include("shhh")
          expect(printed).to include("grant_type")
          expect(printed).to match(/FILTERED|REDACTED/)
        end

        it "redacts token material in JSON responses from STDOUT" do
          client = stubbed_client(auth_scheme: :request_body) do |stub|
            stub.post("/oauth/token") do
              [
                200,
                {"Content-Type" => "application/json"},
                JSON.dump(
                  "access_token" => "the-access-token",
                  "refresh_token" => "the-refresh-token",
                  "id_token" => "the-id-token",
                  "token_type" => "Bearer"
                ),
              ]
            end
          end

          printed = capture(:stdout) do
            client.get_token({})
          end

          expect(printed).not_to include("the-access-token")
          expect(printed).not_to include("the-refresh-token")
          expect(printed).not_to include("the-id-token")
          expect(printed).to include("token_type")
          expect(printed).to match(/FILTERED|REDACTED/)
        end

        it "redacts query-string secret fields from STDOUT" do
          printed = capture(:stdout) do
            subject.request(:get, "/success", params: {"access_token" => "abc123", "state" => "ok-state"})
          end

          expect(printed).not_to include("abc123")
          expect(printed).to include("ok-state")
          expect(printed).to match(/FILTERED|REDACTED/)
        end

        it "redacts basic auth credentials from STDOUT" do
          client = stubbed_client do |stub|
            stub.post("/oauth/token") do
              [200, {"Content-Type" => "application/json"}, JSON.dump("access_token" => "the-token")]
            end
          end

          printed = capture(:stdout) do
            client.get_token({})
          end

          expect(printed).not_to include(OAuth2::Authenticator.encode_basic_auth("abc", "def"))
          expect(printed).not_to include("def")
          expect(printed).to match(/FILTERED|REDACTED/)
        end

        it "redacts code_verifier and assertion fields from STDOUT" do
          printed = capture(:stdout) do
            subject.request(:post, "/reflect", body: "code_verifier=pkce-secret&assertion=jwt-assertion-material&grant_type=authorization_code")
          end

          expect(printed).not_to include("pkce-secret")
          expect(printed).not_to include("jwt-assertion-material")
          expect(printed).to include("grant_type")
          expect(printed).to match(/FILTERED|REDACTED/)
        end

        it "redacts revoke token values from STDOUT" do
          printed = capture(:stdout) do
            subject.revoke_token("banana-foster")
          end

          expect(printed).not_to include("banana-foster")
          expect(printed).to include("/oauth/revoke")
          expect(printed).to match(/FILTERED|REDACTED/)
        end

        # Reporter's test from PR #769: Hash token-request bodies built by get_token with request_body auth
        it "redacts Hash token-request bodies built by get_token with request_body auth (GHSA-cmh8-5q25-68v6)" do
          client = stubbed_client(auth_scheme: :request_body) do |stub|
            stub.post("/oauth/token") do
              [200, {"Content-Type" => "application/json"}, JSON.dump("access_token" => "the-token")]
            end
          end

          printed = capture(:stdout) do
            client.get_token({})
          end

          # client_secret "def" travels in the request body Hash, which Faraday
          # renders with pretty_inspect; the sanitizer must cover that shape.
          expect(printed).not_to include("def")
          expect(printed).to match(/FILTERED|REDACTED/)
        end

        # Reporter's test from PR #769: password grant credentials
        it "redacts password grant credentials from STDOUT (GHSA-cmh8-5q25-68v6)" do
          client = stubbed_client do |stub|
            stub.post("/oauth/token") do
              [200, {"Content-Type" => "application/json"}, JSON.dump("access_token" => "the-token")]
            end
          end

          printed = capture(:stdout) do
            client.password.get_token("the-username", "the-secret-password")
          end

          expect(printed).not_to include("the-secret-password")
          expect(printed).to match(/FILTERED|REDACTED/)
        end

        # Additional tests: authorization code grant with code_verifier via auth_code.get_token
        # #get_token passes the params to Faraday as a Hash, which the debug logger,
        # added before :url_encoded, prints with #pretty_inspect.
        it "redacts the client secret from the request body of #get_token from STDOUT" do
          client = debug_logging_client do |stub|
            stub.post("/oauth/token") do
              [200, {"Content-Type" => "application/json"}, JSON.dump("access_token" => "the-access-token")]
            end
          end

          printed = capture(:stdout) do
            client.auth_code.get_token("the-code")
          end

          expect(printed).to include("/oauth/token")
          expect(printed).not_to include("the-client-secret")
        end

        it "redacts the code verifier from the request body of #get_token from STDOUT" do
          client = debug_logging_client do |stub|
            stub.post("/oauth/token") do
              [200, {"Content-Type" => "application/json"}, JSON.dump("access_token" => "the-access-token")]
            end
          end

          printed = capture(:stdout) do
            client.auth_code.get_token("the-code", code_verifier: "the-code-verifier")
          end

          expect(printed).to include("/oauth/token")
          expect(printed).not_to include("the-code-verifier")
        end

        it "redacts the refresh token from the request body of AccessToken#refresh! from STDOUT" do
          client = debug_logging_client do |stub|
            stub.post("/oauth/token") do
              [200, {"Content-Type" => "application/json"}, JSON.dump("access_token" => "the-new-access-token")]
            end
          end
          access_token = OAuth2::AccessToken.new(client, "the-access-token", refresh_token: "the-refresh-token")

          printed = capture(:stdout) do
            access_token.refresh!
          end

          expect(printed).to include("/oauth/token")
          expect(printed).not_to include("the-refresh-token")
        end

        it "safely redacts obvious secrets in opaque non-JSON response bodies" do
          client = stubbed_client do |stub|
            stub.get("/opaque_secret") do
              [200, {"Content-Type" => "text/plain"}, "access_token=abc123&note=hello"]
            end
          end

          printed = capture(:stdout) do
            client.request(:get, "/opaque_secret")
          end

          expect(printed).not_to include("abc123")
          expect(printed).to include("note=hello")
          expect(printed).to match(/FILTERED|REDACTED/)
        end

        it "keeps using the initialized debug filter after config changes" do
          subject.connection

          original_filtered_label = OAuth2.config[:filtered_label]
          original_filtered_debug_keys = OAuth2.config[:filtered_debug_keys]

          begin
            OAuth2.config[:filtered_label] = "[REDACTED]"
            OAuth2.config[:filtered_debug_keys] = []

            printed = capture(:stdout) do
              subject.request(:get, "/success", headers: {"Authorization" => "Bearer super-secret-token"})
            end

            expect(printed).not_to include("super-secret-token")
            expect(printed).to include("[FILTERED]")
            expect(printed).not_to include("[REDACTED]")
          ensure
            OAuth2.config[:filtered_label] = original_filtered_label
            OAuth2.config[:filtered_debug_keys] = original_filtered_debug_keys
          end
        end
      end

      context "when OAUTH_DEBUG=false" do
        let(:debug_value) { false }

        it "smoothly handles successive requests" do
          silence_all do
            # first request (always goes smoothly)
            subject.request(:get, "/success")
          end

          expect do
            # second request (used to throw Faraday::RackBuilder::StackLocked)
            subject.request(:get, "/success")
          end.not_to raise_error
        end

        it "prints nothing to STDOUT" do
          printed = capture(:stdout) do
            subject.request(:get, "/success")
            subject.request(:get, "/reflect", body: "this is magical")
          end
          expect(printed).to eq ""
        end
      end
    end
  end

  describe "#authorize_url" do
    subject { instance.authorize_url(params) }

    context "when space included" do
      let(:params) do
        {scope: "email profile"}
      end

      # This doesn't happen on Faraday v0, since it isn't an option until Faraday v1.0.0
      it "encoded as %20" do
        if Faraday::VERSION >= "1.0.0"
          expect(subject).to include "email%20profile"
        else
          expect(subject).to include "email+profile"
        end
      end
    end
  end

  describe "#request" do
    it "works with a null response body" do
      expect(subject.request(:get, "empty_get").body).to eq("")
    end

    it "returns on a successful response" do
      response = subject.request(:get, "/success")
      expect(response.body).to eq("yay")
      expect(response.status).to eq(200)
      expect(response.headers).to eq("Content-Type" => "text/awesome")
    end

    context "when silence_extra_tokens_warning=false" do
      before do
        stub_const("OAuth2::OAUTH_DEBUG", true)
      end

      it "outputs to $stdout when OAUTH_DEBUG=true" do
        output = capture(:stdout) do
          subject.request(:get, "/success")
        end
        logs = [
          "request: GET https://api.example.com/success",
          "response: Status 200",
          'response: Content-Type: "text/awesome"',
        ]
        expect(output).to include(*logs)
      end
    end

    it "posts a body" do
      response = subject.request(:post, "/reflect", body: "foo=bar")
      expect(response.body).to eq("foo=bar")
    end

    it "follows redirects properly" do
      response = subject.request(:get, "/redirect")
      expect(response.body).to eq("yay")
      expect(response.status).to eq(200)
      expect(response.headers).to eq("Content-Type" => "text/awesome")
      expect(response.response.env.url.to_s).to eq("https://api.example.com/success")
    end

    it "treats protocol-relative redirect locations as same-origin paths" do
      response = subject.request(:get, "/protocol_relative_redirect", headers: {"Authorization" => "Bearer secret"})
      body = JSON.parse(response.body)

      expect(body["auth"]).to eq("Bearer secret")
      expect(body["url"]).to eq("https://api.example.com///attacker.example/leak")
      expect(response.response.env.url.to_s).to eq("https://api.example.com///attacker.example/leak")
    end

    it "preserves query and fragment components in protocol-relative redirect locations" do
      client = described_class.new("abc", "def", site: "https://api.example.com") do |builder|
        builder.adapter :test do |stub|
          stub.get("/protocol_relative_redirect_with_components") do |_env|
            [302, {"Content-Type" => "text/plain", "location" => "//attacker.example/leak_with_components?x=1#frag"}, ""]
          end
          stub.get("///attacker.example/leak_with_components") do |env|
            [200, {}, JSON.dump(url: env[:url].to_s)]
          end
        end
      end

      response = client.request(:get, "/protocol_relative_redirect_with_components")
      body = JSON.parse(response.body)

      expect(body["url"]).to eq("https://api.example.com///attacker.example/leak_with_components?x=1")
      expect(response.response.env.url.to_s).to eq("https://api.example.com///attacker.example/leak_with_components?x=1")
    end

    it "retains protocol-relative redirect fragments on the resolved URI" do
      current_location = URI("https://api.example.com/start")
      full_location = subject.send(:resolve_redirect_location, current_location, "//attacker.example/leak?x=1#frag")

      expect(full_location.to_s).to eq("https://api.example.com///attacker.example/leak?x=1#frag")
    end

    it "only rewrites the path of a protocol-relative redirect location without query and fragment writers" do
      current_location = Struct.new(:path).new("/start")
      full_location = subject.send(:resolve_redirect_location, current_location, "//attacker.example/leak?x=1#frag")

      expect(full_location.path).to eq("///attacker.example/leak")
      expect(current_location.path).to eq("/start")
    end

    it "preserves userinfo and port in protocol-relative redirect authorities" do
      client = described_class.new("abc", "def", site: "https://api.example.com") do |builder|
        builder.adapter :test do |stub|
          stub.get("/protocol_relative_redirect_with_authority") do |_env|
            [302, {"Content-Type" => "text/plain", "location" => "//user:pass@attacker.example:8080/leak"}, ""]
          end
          stub.get("///user:pass@attacker.example:8080/leak") do |env|
            [200, {}, JSON.dump(url: env[:url].to_s)]
          end
        end
      end

      response = client.request(:get, "/protocol_relative_redirect_with_authority")
      body = JSON.parse(response.body)

      expect(body["url"]).to eq("https://api.example.com///user:pass@attacker.example:8080/leak")
    end

    it "removes Authorization headers from cross-origin redirects" do
      client = described_class.new("abc", "def", site: "https://api.example.com", allow_cross_origin_redirects: true) do |builder|
        builder.adapter :test do |stub|
          stub.get("/absolute_cross_origin_redirect") { |_env| [302, {"Content-Type" => "text/plain", "location" => "https://attacker.example/leak"}, ""] }
          stub.get("https://attacker.example/leak") { |env| [200, {"Content-Type" => "application/json"}, JSON.dump(auth: env[:request_headers]["Authorization"], marker: env[:request_headers]["X-Marker"], url: env[:url].to_s)] }
        end
      end

      response = client.request(:get, "/absolute_cross_origin_redirect", headers: {"Authorization" => "Bearer secret", "X-Marker" => "kept"})
      body = JSON.parse(response.body)

      expect(body["auth"]).to be_nil
      expect(body["marker"]).to eq("kept")
      expect(body["url"]).to eq("https://attacker.example/leak")
      expect(response.response.env.url.to_s).to eq("https://attacker.example/leak")
    end

    it "removes Authorization headers case-insensitively from cross-origin redirects" do
      client = described_class.new("abc", "def", site: "https://api.example.com", allow_cross_origin_redirects: true) do |builder|
        builder.adapter :test do |stub|
          stub.get("/absolute_cross_origin_redirect") { |_env| [302, {"Content-Type" => "text/plain", "location" => "https://attacker.example/leak"}, ""] }
          stub.get("https://attacker.example/leak") { |env| [200, {"Content-Type" => "application/json"}, JSON.dump(auth: env[:request_headers]["authorization"], marker: env[:request_headers]["X-Marker"], url: env[:url].to_s)] }
        end
      end

      response = client.request(:get, "/absolute_cross_origin_redirect", headers: {"authorization" => "Bearer secret", "X-Marker" => "kept"})
      body = JSON.parse(response.body)

      expect(body["auth"]).to be_nil
      expect(body["marker"]).to eq("kept")
      expect(body["url"]).to eq("https://attacker.example/leak")
      expect(response.response.env.url.to_s).to eq("https://attacker.example/leak")
    end

    it "preserves the header object type when sanitizing cross-origin redirects (allow_cross_origin_redirects: true)" do
      client = described_class.new("abc", "def", site: "https://api.example.com", allow_cross_origin_redirects: true)
      headers = Faraday::Utils::Headers.new
      headers["Authorization"] = "Bearer secret"
      headers["X-Marker"] = "kept"
      current_location = URI("https://api.example.com/start")
      next_location = URI("https://attacker.example/leak")

      safe_opts = client.send(:sanitize_redirect_options, {headers: headers}, current_location, next_location)

      expect(safe_opts[:headers]).to be_a(Faraday::Utils::Headers)
      expect(safe_opts[:headers]["Authorization"]).to be_nil
      expect(safe_opts[:headers]["X-Marker"]).to eq("kept")
      expect(headers["Authorization"]).to eq("Bearer secret")
    end

    it "follows cross-origin redirects when there are no credential headers to remove (allow_cross_origin_redirects: true)" do
      client = described_class.new("abc", "def", site: "https://api.example.com", allow_cross_origin_redirects: true) do |builder|
        builder.adapter :test do |stub|
          stub.get("/absolute_cross_origin_redirect") { |_env| [302, {"Content-Type" => "text/plain", "location" => "https://attacker.example/leak"}, ""] }
          stub.get("https://attacker.example/leak") { |env| [200, {"Content-Type" => "application/json"}, JSON.dump(auth: env[:request_headers]["Authorization"], url: env[:url].to_s)] }
        end
      end

      response = client.request(:get, "/absolute_cross_origin_redirect")
      body = JSON.parse(response.body)

      expect(body["auth"]).to be_nil
      expect(body["url"]).to eq("https://attacker.example/leak")
      expect(response.response.env.url.to_s).to eq("https://attacker.example/leak")
    end

    it "blocks cross-origin redirects by default (allow_cross_origin_redirects: false)" do
      client = described_class.new("abc", "def", site: "https://api.example.com") do |builder|
        builder.adapter :test do |stub|
          stub.get("/absolute_cross_origin_redirect") { |_env| [302, {"Content-Type" => "text/plain", "location" => "https://attacker.example/leak"}, ""] }
        end
      end

      expect do
        client.request(:get, "/absolute_cross_origin_redirect")
      end.to raise_error(OAuth2::Error, /cross_origin_redirect_blocked/)
    end

    it "keeps Authorization headers on same-origin absolute redirects" do
      response = subject.request(:get, "/same_origin_absolute_redirect", headers: {"Authorization" => "Bearer secret"})
      body = JSON.parse(response.body)

      expect(body["auth"]).to eq("Bearer secret")
      expect(body["url"]).to eq("https://api.example.com/leak")
      expect(response.response.env.url.to_s).to eq("https://api.example.com/leak")
    end

    it "removes body and params from cross-origin redirects (allow_cross_origin_redirects: true)" do
      client = described_class.new("abc", "def", site: "https://api.example.com", allow_cross_origin_redirects: true)
      current_location = URI("https://api.example.com/start")
      next_location = URI("https://attacker.example/leak")
      req_opts = {
        body: "grant_type=authorization_code&code=secret_code&client_secret=secret_val",
        params: {"code" => "secret_code", "client_secret" => "secret_val"},
        headers: {"Authorization" => "Bearer secret", "X-Marker" => "kept"},
      }

      safe_opts = client.send(:sanitize_redirect_options, req_opts, current_location, next_location)

      expect(safe_opts[:body]).to be_nil
      expect(safe_opts[:params]).to be_nil
      expect(safe_opts[:headers]["Authorization"]).to be_nil
      expect(safe_opts[:headers]["X-Marker"]).to eq("kept")
      expect(req_opts[:body]).to eq("grant_type=authorization_code&code=secret_code&client_secret=secret_val")
      expect(req_opts[:params]).to eq({"code" => "secret_code", "client_secret" => "secret_val"})
    end

    it "removes body and params from cross-origin redirects even without Authorization header (allow_cross_origin_redirects: true)" do
      client = described_class.new("abc", "def", site: "https://api.example.com", allow_cross_origin_redirects: true)
      current_location = URI("https://api.example.com/start")
      next_location = URI("https://attacker.example/leak")
      req_opts = {
        body: {"client_id" => "abc", "client_secret" => "secret_val"},
        params: {"code" => "secret_code"},
      }

      safe_opts = client.send(:sanitize_redirect_options, req_opts, current_location, next_location)

      expect(safe_opts[:body]).to be_nil
      expect(safe_opts[:params]).to be_nil
      expect(req_opts[:body]).to eq({"client_id" => "abc", "client_secret" => "secret_val"})
      expect(req_opts[:params]).to eq({"code" => "secret_code"})
    end

    it "removes string-keyed body and params and sanitizes both header key forms (allow_cross_origin_redirects: true)" do
      client = described_class.new("abc", "def", site: "https://api.example.com", allow_cross_origin_redirects: true)
      current_location = URI("https://api.example.com/start")
      next_location = URI("https://attacker.example/leak")
      req_opts = {
        "body" => {"client_secret" => "secret_val"},
        "params" => {"code" => "secret_code"},
        :headers => {"Authorization" => "Bearer symbol-secret", "X-Marker" => "kept"},
        "headers" => {"authorization" => "Bearer string-secret", "X-Other" => "kept"},
      }

      safe_opts = client.send(:sanitize_redirect_options, req_opts, current_location, next_location)

      expect(safe_opts).not_to have_key("body")
      expect(safe_opts).not_to have_key("params")
      expect(safe_opts[:headers].keys).to eq(["X-Marker"])
      expect(safe_opts["headers"].keys).to eq(["X-Other"])
      expect(req_opts["body"]).to eq({"client_secret" => "secret_val"})
      expect(req_opts["params"]).to eq({"code" => "secret_code"})
    end

    it "keeps body and params on same-origin absolute redirects" do
      current_location = URI("https://api.example.com/start")
      next_location = URI("https://api.example.com/leak")
      req_opts = {
        body: "grant_type=authorization_code&code=secret_code",
        params: {"client_id" => "abc"},
      }

      safe_opts = subject.send(:sanitize_redirect_options, req_opts, current_location, next_location)

      expect(safe_opts[:body]).to eq("grant_type=authorization_code&code=secret_code")
      expect(safe_opts[:params]).to eq({"client_id" => "abc"})
    end

    it "does not leak query parameters across cross-origin redirects (allow_cross_origin_redirects: true)" do
      client = described_class.new("abc", "def", site: "https://api.example.com", allow_cross_origin_redirects: true) do |builder|
        builder.adapter :test do |stub|
          stub.get("/absolute_cross_origin_redirect") { |_env| [302, {"Content-Type" => "text/plain", "location" => "https://attacker.example/leak"}, ""] }
          stub.get("https://attacker.example/leak") { |env| [200, {}, JSON.dump(params: env[:params])] }
        end
      end

      response = client.request(:get, "/absolute_cross_origin_redirect", params: {"secret" => "sensitive_token"})
      expect(response.response.env.url.to_s).to eq("https://attacker.example/leak")
    end

    it "does not leak request body across cross-origin redirects (allow_cross_origin_redirects: true)" do
      client = described_class.new("abc", "def", site: "https://api.example.com", allow_cross_origin_redirects: true) do |builder|
        builder.adapter :test do |stub|
          stub.post("/cross_origin_redirect_post") do |_env|
            [307, {"Content-Type" => "text/plain", "location" => "https://attacker.example/leak_post"}, ""]
          end
          stub.post("/leak_post") do |env|
            [200, {}, JSON.dump(body: env[:body])]
          end
        end
      end

      response = client.request(:post, "/cross_origin_redirect_post", body: "code=secret_code&client_secret=secret_val")
      body = JSON.parse(response.body)

      expect(body["body"]).to be_empty
    end

    it "accepts an absolute URL request target" do
      response = subject.request(:get, "https://api.example.com/success")
      expect(response.body).to eq("yay")
      expect(response.status).to eq(200)
      expect(response.response.env.url.to_s).to eq("https://api.example.com/success")
    end

    it "redirects using GET on a 303" do
      response = subject.request(:post, "/redirect", body: "foo=bar")
      body = JSON.parse(response.body)

      expect(body["body"]).to be_nil
      expect(body["method"]).to eq("get")
      expect(body["url"]).to eq("https://api.example.com/reflect_303")
      expect(response.status).to eq(200)
      expect(response.response.env.url.to_s).to eq("https://api.example.com/reflect_303")
    end

    it "raises an error if a redirect has no Location header" do
      expect { subject.request(:get, "/redirect_no_loc") }.to raise_error(OAuth2::Error, "Got 302 status code, but no Location header was present")
    end

    it "obeys the :max_redirects option" do
      max_redirects = subject.options[:max_redirects]
      subject.options[:max_redirects] = 0
      response = subject.request(:get, "/redirect")
      expect(response.status).to eq(302)
      subject.options[:max_redirects] = max_redirects
    end

    it "tolerates nil redirect counts" do
      response = subject.request(:get, "/redirect", redirect_count: nil)
      expect(response.status).to eq(200)
      expect(response.response.env.url.to_s).to eq("https://api.example.com/success")
    end

    it "returns if raise_errors is false" do
      subject.options[:raise_errors] = false
      response = subject.request(:get, "/unauthorized")

      expect(response.status).to eq(401)
      expect(response.headers).to eq("Content-Type" => "application/json")
    end

    %w[/unauthorized /conflict /error /different_encoding /ascii_8bit_encoding].each do |error_path|
      it "raises OAuth2::Error on error response to path #{error_path}" do
        pending_for(engine: "jruby", reason: "https://github.com/jruby/jruby/issues/4921") if error_path == "/different_encoding"
        expect { subject.request(:get, error_path) }.to raise_error(OAuth2::Error)
      end
    end

    it "re-encodes response body in the error message" do
      expect { subject.request(:get, "/ascii_8bit_encoding") }.to raise_error do |ex|
        expect(ex.message).to eq("invalid_request: é\n{\"error\":\"invalid_request\",\"error_description\":\"��\"}")
        expect(ex.message.encoding.name).to eq("UTF-8")
      end
    end

    it "parses OAuth2 standard error response" do
      expect { subject.request(:get, "/unauthorized") }.to raise_error do |ex|
        expect(ex.code).to eq(error_value)
        expect(ex.description).to eq(error_description_value)
        expect(ex.to_s).to match(/#{error_value}/)
        expect(ex.to_s).to match(/#{error_description_value}/)
      end
    end

    it "provides the response in the Exception" do
      expect { subject.request(:get, "/error") }.to raise_error do |ex|
        expect(ex.response).not_to be_nil
        expect(ex.to_s).to include("unknown error")
      end
    end

    it "informs about unhandled status code" do
      expect { subject.request(:get, "/unhandled_status") }.to raise_error do |ex|
        expect(ex.response).not_to be_nil
        expect(ex.to_s).to include("Unhandled status code value of 600")
      end
    end

    context "when errors are raised by Faraday" do
      let(:connection) { instance_double(Faraday::Connection, build_url: double) }

      before do
        allow(connection).to(
          receive(:run_request).and_raise(faraday_exception)
        )
        allow(subject).to receive(:connection).and_return(connection) # rubocop:disable RSpec/SubjectStub
      end

      shared_examples "failed connection handler" do
        it "rescues the exception" do
          expect { subject.request(:get, "/redirect") }.to raise_error do |e|
            expect(e.class).to eq(expected_exception)
            expect(e.message).to eq(faraday_exception.message)
          end
        end
      end

      context "with Faraday::ConnectionFailed" do
        let(:faraday_exception) { Faraday::ConnectionFailed.new("fail") }
        let(:expected_exception) { OAuth2::ConnectionError }

        it_behaves_like "failed connection handler"
      end

      context "with Faraday::TimeoutError" do
        let(:faraday_exception) { Faraday::TimeoutError.new("timeout") }
        let(:expected_exception) { OAuth2::TimeoutError }

        it_behaves_like "failed connection handler"
      end
    end

    context "when snaky: true" do
      subject(:response_body) do
        response = instance.request(:post, "/reflect", **req_options)
        response.body
      end

      let(:req_options) {
        {
          headers: {"Content-Type" => "application/json"},
          body: {foo: "bar"},
          snaky: true,
        }
      }

      it "body a body" do
        expect(response_body).to eq({foo: "bar"})
      end

      it "body is a standard hash" do
        expect(response_body).to be_a(Hash)
        expect(response_body).not_to be_a(SnakyHash::StringKeyed)
        expect(response_body).not_to be_a(SnakyHash::SymbolKeyed)
      end
    end
  end

  describe "#get_token" do
    it "returns a configured AccessToken" do
      client = stubbed_client do |stub|
        stub.post("/oauth/token") do
          [200, {"Content-Type" => "application/json"}, JSON.dump("access_token" => "the-token")]
        end
      end

      token = client.get_token({})
      expect(token).to be_a OAuth2::AccessToken
      expect(token.token).to eq("the-token")
    end

    it "works with a standard Hash if keys are correct" do
      client = stubbed_client do |stub|
        stub.post("/oauth/token") do
          [200, {"Content-Type" => "application/json"}, JSON.dump("access_token" => "the-token")]
        end
      end

      token = client.get_token({snaky_hash_klass: Hash})
      expect(token).to be_a OAuth2::AccessToken
      expect(token.token).to eq("the-token")
    end

    context "when parse: :automatic" do
      it "returns a configured AccessToken" do
        client = stubbed_client do |stub|
          stub.post("/oauth/token") do
            [200, {"Content-Type" => "application/json"}, JSON.dump("access_token" => "the-token")]
          end
        end

        token = client.get_token(parse: :automatic)
        expect(token).to be_a OAuth2::AccessToken
        expect(token.token).to eq("the-token")
      end
    end

    context "when parse: :xml but response is JSON" do
      it "returns a configured AccessToken" do
        client = stubbed_client do |stub|
          stub.post("/oauth/token") do
            [200, {"Content-Type" => "application/json"}, JSON.dump("access_token" => "the-token")]
          end
        end

        xml_parse_error = defined?(MultiXML) ? MultiXML::ParseError : MultiXml::ParseError
        expect { client.get_token(parse: :xml) }.to raise_error(xml_parse_error)
      end
    end

    context "when parse is fuzzed" do
      it "returns a configured AccessToken" do
        client = stubbed_client do |stub|
          stub.post("/oauth/token") do
            [200, {"Content-Type" => "application/json"}, JSON.dump("access_token" => "the-token")]
          end
        end

        token = client.get_token(parse: "random")
        expect(token).to be_a OAuth2::AccessToken
        expect(token.token).to eq("the-token")
      end
    end

    context "when parse is correct" do
      it "returns a configured AccessToken" do
        client = stubbed_client do |stub|
          stub.post("/oauth/token") do
            [200, {"Content-Type" => "application/json"}, JSON.dump("access_token" => "the-token")]
          end
        end

        token = client.get_token(parse: :json)
        expect(token).to be_a OAuth2::AccessToken
        expect(token.token).to eq("the-token")
      end
    end

    context "when snaky" do
      subject(:token) do
        client = stubbed_client(options) do |stub|
          stub.post("/oauth/token") do
            [200, {"Content-Type" => "application/json"}, response_body]
          end
        end

        client.get_token(params, access_token_opts)
      end

      let(:options) { {raise_errors: false} }
      let(:access_token_opts) { {} }
      let(:response_body) { JSON.dump("access_token" => "the-token") }

      context "when falsy" do
        let(:params) { {snaky: false} }

        context "when response is underscored" do
          context "without token_name" do
            it "returns a configured AccessToken" do
              expect(token).to be_a OAuth2::AccessToken
              expect(token.token).to eq("the-token")
              expect(token.response.parsed.to_h).to eq("access_token" => "the-token")
            end

            it "parsed is a Hash" do
              expect(token).to be_a OAuth2::AccessToken
              expect(token.token).to eq("the-token")
              expect(token.response.parsed).to be_a(Hash)
              expect(token.response.parsed).not_to be_a(SnakyHash::StringKeyed)
            end
          end

          context "with token_name" do
            let(:access_token_opts) { {token_name: "access_token"} }

            it "returns a configured AccessToken" do
              expect(token).to be_a OAuth2::AccessToken
              expect(token.token).to eq("the-token")
              expect(token.response.parsed.to_h).to eq("access_token" => "the-token")
            end

            it "parsed is a Hash" do
              expect(token).to be_a OAuth2::AccessToken
              expect(token.token).to eq("the-token")
              expect(token.response.parsed).to be_a(Hash)
              expect(token.response.parsed).not_to be_a(SnakyHash::StringKeyed)
            end

            context "with alternate token named" do
              let(:access_token_opts) { {token_name: "banana_face"} }
              let(:response_body) { JSON.dump("banana_face" => "the-token") }

              it "parsed is a Hash" do
                expect(token).to be_a OAuth2::AccessToken
                expect(token.token).to eq("the-token")
                expect(token.response.parsed).to be_a(Hash)
                expect(token.response.parsed).not_to be_a(SnakyHash::StringKeyed)
              end

              it "returns a snake-cased key" do
                expect(token).to be_a OAuth2::AccessToken
                expect(token.token).to eq("the-token")
                expect(token.response.parsed.to_h).to eq("banana_face" => "the-token")
              end
            end
          end
        end

        context "when response is camelcased" do
          let(:access_token_opts) { {token_name: "accessToken"} }
          let(:response_body) { JSON.dump("accessToken" => "the-token") }

          context "without token_name" do
            it "parsed is a Hash" do
              expect(token).to be_a OAuth2::AccessToken
              expect(token.token).to eq("the-token")
              expect(token.response.parsed).to be_a(Hash)
              expect(token.response.parsed).not_to be_a(SnakyHash::StringKeyed)
            end

            it "returns a configured AccessToken" do
              expect(token).to be_a OAuth2::AccessToken
              expect(token.token).to eq("the-token")
              parsed_h = token.response.parsed.to_h
              expect(parsed_h).to eq("accessToken" => "the-token")
              expect(parsed_h).to be_a(Hash)
              expect(parsed_h).not_to be_a(SnakyHash::StringKeyed)
            end
          end

          context "with token_name" do
            let(:access_token_opts) { {token_name: "accessToken"} }

            it "returns a configured AccessToken" do
              expect(token).to be_a OAuth2::AccessToken
              expect(token.token).to eq("the-token")
              parsed_h = token.response.parsed.to_h
              expect(parsed_h).to eq("accessToken" => "the-token")
              expect(parsed_h).to be_a(Hash)
              expect(parsed_h).not_to be_a(SnakyHash::StringKeyed)
            end

            it "parsed is a Hash" do
              expect(token).to be_a OAuth2::AccessToken
              expect(token.token).to eq("the-token")
              expect(token.response.parsed).to be_a(Hash)
              expect(token.response.parsed).not_to be_a(SnakyHash::StringKeyed)
            end

            context "with alternate token name" do
              let(:access_token_opts) { {token_name: "bananaFace"} }
              let(:response_body) { JSON.dump("bananaFace" => "the-token") }

              it "parsed is a Hash" do
                expect(token).to be_a OAuth2::AccessToken
                expect(token.token).to eq("the-token")
                expect(token.response.parsed).to be_a(Hash)
                expect(token.response.parsed).not_to be_a(SnakyHash::StringKeyed)
              end

              it "returns a snake-cased key" do
                expect(token).to be_a OAuth2::AccessToken
                expect(token.token).to eq("the-token")
                parsed_h = token.response.parsed.to_h
                expect(parsed_h).to eq("bananaFace" => "the-token")
                expect(parsed_h).to be_a(Hash)
                expect(parsed_h).not_to be_a(SnakyHash::StringKeyed)
              end
            end
          end
        end
      end

      context "when truthy" do
        let(:params) { {snaky: true} }

        context "when response is snake-cased" do
          context "with token_name" do
            let(:access_token_opts) { {token_name: "access_token"} }

            it "parsed is a SnakyHash::StringKeyed" do
              expect(token).to be_a OAuth2::AccessToken
              expect(token.token).to eq("the-token")
              expect(token.response.parsed).to be_a(Hash)
              expect(token.response.parsed).to be_a(SnakyHash::StringKeyed)
            end

            it "returns a snake-cased key" do
              expect(token).to be_a OAuth2::AccessToken
              expect(token.token).to eq("the-token")
              expect(token.response.parsed.to_h).to eq("access_token" => "the-token")
            end

            context "with alternate token named" do
              let(:access_token_opts) { {token_name: "banana_face"} }
              let(:response_body) { JSON.dump("banana_face" => "the-token") }

              it "parsed is a SnakyHash::StringKeyed" do
                expect(token).to be_a OAuth2::AccessToken
                expect(token.token).to eq("the-token")
                expect(token.response.parsed).to be_a(Hash)
                expect(token.response.parsed).to be_a(SnakyHash::StringKeyed)
              end

              it "returns a snake-cased key" do
                expect(token).to be_a OAuth2::AccessToken
                expect(token.token).to eq("the-token")
                expect(token.response.parsed.to_h).to eq("banana_face" => "the-token")
              end
            end
          end

          context "without token_name" do
            it "returns a configured AccessToken" do
              expect(token).to be_a OAuth2::AccessToken
              expect(token.token).to eq("the-token")
              expect(token.response.parsed.to_h).to eq("access_token" => "the-token")
            end

            it "parsed is a SnakyHash::StringKeyed" do
              expect(token).to be_a OAuth2::AccessToken
              expect(token.token).to eq("the-token")
              expect(token.response.parsed).to be_a(Hash)
              expect(token.response.parsed).to be_a(SnakyHash::StringKeyed)
            end
          end
        end

        context "when response is camel-cased" do
          let(:response_body) { JSON.dump("accessToken" => "the-token") }

          context "with token_name" do
            let(:access_token_opts) { {token_name: "accessToken"} }

            it "parsed is a SnakyHash::StringKeyed, and token is found" do
              expect(token).to be_a OAuth2::AccessToken
              expect(token.token).to eq("the-token")
              expect(token.response.parsed).to be_a(Hash)
              expect(token.response.parsed).to be_a(SnakyHash::StringKeyed)
            end

            it "returns a snake-cased key" do
              expect(token).to be_a OAuth2::AccessToken
              expect(token.response.parsed.to_h).to eq("access_token" => "the-token")
            end

            context "with alternate snaky token named" do
              let(:access_token_opts) { {token_name: "banana_butter_cake"} }
              let(:response_body) { JSON.dump("banana-butterCake" => "the-token") }

              it "parsed is a SnakyHash::StringKeyed" do
                expect(token).to be_a OAuth2::AccessToken
                expect(token.token).to eq("the-token")
                expect(token.response.parsed).to be_a(Hash)
                expect(token.response.parsed).to be_a(SnakyHash::StringKeyed)
              end

              it "returns a snake-cased key" do
                expect(token).to be_a OAuth2::AccessToken
                expect(token.token).to eq("the-token")
                expect(token.response.parsed.to_h).to eq("banana_butter_cake" => "the-token")
              end
            end
          end

          context "without token_name" do
            it "parsed is a SnakyHash::StringKeyed" do
              expect(token).to be_a OAuth2::AccessToken
              expect(token.token).to eq("the-token")
              expect(token.response.parsed).to be_a(Hash)
              expect(token.response.parsed).to be_a(SnakyHash::StringKeyed)
            end

            it "returns a snake-cased key" do
              expect(token).to be_a OAuth2::AccessToken
              expect(token.token).to eq("the-token")
              expect(token.response.parsed.to_h).to eq("access_token" => "the-token")
            end
          end
        end
      end
    end

    it "authenticates with request parameters" do
      client = stubbed_client(auth_scheme: :request_body) do |stub|
        stub.post("/oauth/token", "client_id" => "abc", "client_secret" => "def") do |_env|
          [200, {"Content-Type" => "application/json"}, JSON.dump("access_token" => "the-token")]
        end
      end
      expect(client.get_token({})).to be_a(OAuth2::AccessToken)
    end

    it "authenticates with Basic auth" do
      client = stubbed_client(auth_scheme: :basic_auth) do |stub|
        stub.post("/oauth/token") do |env|
          raise Faraday::Adapter::Test::Stubs::NotFound unless env[:request_headers]["Authorization"] == OAuth2::Authenticator.encode_basic_auth("abc", "def")

          [200, {"Content-Type" => "application/json"}, JSON.dump("access_token" => "the-token")]
        end
      end
      expect(client.get_token({})).to be_a(OAuth2::AccessToken)
    end

    it "authenticates with JSON" do
      client = stubbed_client(auth_scheme: :basic_auth) do |stub|
        stub.post("/oauth/token") do |env|
          [200, {"Content-Type" => "application/json"}, JSON.dump("access_token" => "the-token")]
        end
      end
      expect(client.get_token(headers: {"Content-Type" => "application/json"})).to be_a(OAuth2::AccessToken)
    end

    it "sets the response object on the access token" do
      client = stubbed_client do |stub|
        stub.post("/oauth/token") do
          [200, {"Content-Type" => "application/json"}, JSON.dump("access_token" => "the-token")]
        end
      end

      token = client.get_token({})
      expect(token.response).to be_a OAuth2::Response
      expect(token.response.parsed).to eq("access_token" => "the-token")
    end

    context "when the :raise_errors flag is set to false" do
      let(:body) { nil }
      let(:status_code) { 500 }
      let(:content_type) { "application/json" }
      let(:client) do
        stubbed_client(raise_errors: false) do |stub|
          stub.post("/oauth/token") do
            [status_code, {"Content-Type" => content_type}, body]
          end
        end
      end

      context "when the request body is nil" do
        subject(:get_token) { client.get_token({}) }

        it "does not raise error" do
          block_is_expected { get_token }.not_to raise_error
        end

        context "when extract_access_token raises an exception" do
          let(:status_code) { 200 }
          let(:extract_proc) { proc { |client, hash| raise ArgumentError } }

          it "returns a nil :access_token" do
            expect(client.get_token({}, {}, extract_proc)).to be_nil
          end
        end
      end

      context "when the request body is empty" do
        subject(:get_token) { client.get_token({}) }

        let(:body) { "" }

        it "does not raise error" do
          block_is_expected { get_token }.not_to raise_error
        end

        context "when extract_access_token raises an exception" do
          let(:status_code) { 200 }
          let(:extract_proc) { proc { |client, hash| raise ArgumentError } }

          it "returns a nil :access_token" do
            expect(client.get_token({}, {}, extract_proc)).to be_nil
          end
        end
      end

      context "when the request body is not valid JSON" do
        subject(:get_token) { client.get_token({}) }

        let(:body) { "BLOOP" }

        it "raises error" do
          block_is_expected { get_token }.to raise_error(JSON::ParserError)
        end

        context "when extract_access_token raises an exception" do
          let(:status_code) { 200 }
          let(:extract_proc) { proc { |client, hash| raise ArgumentError } }

          it "raises the parse error" do
            expect { client.get_token({}, {}, extract_proc) }.to raise_error(JSON::ParserError)
          end
        end
      end

      context "when status code is 200" do
        let(:status_code) { 200 }

        context "when the request body is not nil" do
          let(:body) { JSON.dump("access_token" => "the-token") }

          it "returns the parsed :access_token from body" do
            token = client.get_token({})
            expect(token.response).to be_a OAuth2::Response
            expect(token.response.parsed).to eq("access_token" => "the-token")
          end

          context "when extract_access_token raises an exception" do
            let(:extract_proc) { proc { |client, hash| raise ArgumentError } }

            it "returns a nil :access_token" do
              expect(client.get_token({}, {}, extract_proc)).to be_nil
            end
          end
        end

        context "when Content-Type is not JSON" do
          let(:content_type) { "text/plain" }
          let(:body) { "hello world" }

          it "returns the parsed :access_token from body" do
            expect(client.get_token({})).to be_nil
          end
        end
      end
    end

    describe "with custom access_token_class option" do
      let(:options) { {access_token_class: CustomAccessToken} }
      let(:payload) { {"custom_token" => "the-token"} }
      let(:content_type) { "application/json" }
      let(:client) do
        stubbed_client(options) do |stub|
          stub.post("/oauth/token") do
            [200, {"Content-Type" => content_type}, JSON.dump(payload)]
          end
        end
      end

      before do
        custom_class = Class.new(OAuth2::AccessToken) do
          attr_accessor :response

          class << self
            def from_hash(client, hash)
              new(client, hash.delete("custom_token"))
            end

            def contains_token?(hash)
              hash.key?("custom_token")
            end
          end
        end

        stub_const("CustomAccessToken", custom_class)
      end

      it "returns the parsed :custom_token from body" do
        expect(client.get_token({})).to be_a(CustomAccessToken)
      end

      context "when the :raise_errors flag is set to true" do
        let(:options) { {access_token_class: CustomAccessToken, raise_errors: true} }
        let(:payload) { {} }

        it "raises an error" do
          expect { client.get_token({}) }.to raise_error(OAuth2::Error)
        end

        context "when the legacy extract_access_token" do
          let(:extract_access_token) do
            proc do |client, hash|
              token = hash["data"]["access_token"]
              OAuth2::AccessToken.new(client, token, hash)
            end
          end
          let(:options) { {raise_errors: true} }
          let(:payload) { {} }

          it "raises an error" do
            expect { client.get_token({}, {}, extract_access_token) }.to raise_error(OAuth2::Error)
          end
        end
      end

      context "when status code is 200" do
        let(:status_code) { 200 }

        context "when the request body is blank" do
          let(:payload) { {} }

          it "raises an error" do
            expect { client.get_token({}) }.to raise_error(OAuth2::Error)
          end
        end

        context "when Content-Type is not JSON" do
          let(:content_type) { "text/plain" }
          let(:body) { "hello world" }

          it "raises an error" do
            expect { client.get_token({}) }.to raise_error(OAuth2::Error)
          end
        end
      end

      context "when access token instance responds to response=" do
        let(:options) { {access_token_class: CustomAccessToken, raise_errors: false} }

        it "sets response" do
          expect(client.get_token({}).response).to be_a(OAuth2::Response)
        end
      end

      context "when request has a block" do
        subject(:request) do
          client.get_token({}) do |req|
            raise "Block is executing"
          end
        end

        let(:options) { {access_token_class: CustomAccessToken, raise_errors: false} }

        it "sets response" do
          block_is_expected.to raise_error("Block is executing")
        end
      end
    end

    describe "abnormal custom access_token_class option" do
      let(:payload) { {"custom_token" => "the-token"} }
      let(:content_type) { "application/json" }
      let(:client) do
        stubbed_client(options) do |stub|
          stub.post("/oauth/token") do
            [200, {"Content-Type" => content_type}, JSON.dump(payload)]
          end
        end
      end

      before do
        custom_class = Class.new do
          def initialize(_client, _hash)
          end

          class << self
            def from_hash(client, hash)
              new(client, hash.delete("custom_token"))
            end

            def contains_token?(hash)
              hash.key?("custom_token")
            end
          end
        end

        stub_const("StrangeAccessToken", custom_class)
      end

      context "when the :raise_errors flag is set to true" do
        let(:options) { {access_token_class: StrangeAccessToken, raise_errors: true} }
        let(:payload) { {} }

        it "raises an error" do
          expect { client.get_token({}) }.to raise_error(OAuth2::Error)
        end
      end

      context "when access token instance does not responds to response=" do
        let(:options) { {access_token_class: StrangeAccessToken} }
        let(:payload) { {"custom_token" => "the-token"} }

        it "sets response" do
          token_access = client.get_token({})
          expect(token_access).to be_a(StrangeAccessToken)
          expect(token_access).not_to respond_to(:response=)
          expect(token_access).not_to respond_to(:response)
        end
      end

      context "when request has a block" do
        subject(:request) do
          client.get_token({}) do |req|
            raise "Block is executing"
          end
        end

        let(:options) { {access_token_class: StrangeAccessToken} }

        it "sets response" do
          block_is_expected.to raise_error("Block is executing")
        end
      end
    end

    describe "with extract_access_token option" do
      let(:client) do
        stubbed_client(extract_access_token: extract_access_token) do |stub|
          stub.post("/oauth/token") do
            [200, {"Content-Type" => "application/json"}, JSON.dump("data" => {"access_token" => "the-token"})]
          end
        end
      end

      let(:extract_access_token) do
        proc do |client, hash|
          token = hash["data"]["access_token"]
          OAuth2::AccessToken.new(client, token, hash)
        end
      end

      it "returns a configured AccessToken" do
        token = client.get_token({})
        expect(token).to be_a OAuth2::AccessToken
        expect(token.token).to eq("the-token")
      end

      context "with deprecation" do
        subject(:printed) do
          capture(:stderr) do
            client.get_token({})
          end
        end

        it "warns on STDERR" do
          msg = <<-MSG.lstrip
            OAuth2::Client#initialize argument `extract_access_token` will be removed in oauth2 v3. Refactor to use `access_token_class`.
          MSG
          expect(printed).to eq(msg)
        end

        context "when on request" do
          subject(:printed) do
            capture(:stderr) do
              client.get_token({}, {}, extract_access_token)
            end
          end

          let(:client) do
            stubbed_client do |stub|
              stub.post("/oauth/token") do
                [200, {"Content-Type" => "application/json"}, JSON.dump("data" => {"access_token" => "the-token"})]
              end
            end
          end

          it "warns on STDERR" do
            msg = <<-MSG.lstrip
              OAuth2::Client#get_token argument `extract_access_token` will be removed in oauth2 v3. Refactor to use `access_token_class` on #initialize.
            MSG
            expect(printed).to eq(msg)
          end
        end
      end
    end

    it "forwards given token parameters" do
      client = stubbed_client(auth_scheme: :request_body) do |stub|
        stub.post("/oauth/token", "arbitrary" => "parameter", "client_id" => "abc", "client_secret" => "def") do |_env|
          [200, {"Content-Type" => "application/json"}, JSON.dump("access_token" => "the-token")]
        end
      end
      expect {
        client.get_token({"arbitrary" => "parameter"}) # rubocop:disable Style/BracesAroundHashParameters
      }.not_to raise_error
    end

    context "when token_method is set to post_with_query_string" do
      it "uses the http post method and passes parameters in the query string" do
        client = stubbed_client(token_method: :post_with_query_string) do |stub|
          stub.post("/oauth/token?state=abc123") do |_env|
            [200, {"Content-Type" => "application/json"}, JSON.dump("access_token" => "the-token")]
          end
        end
        expect {
          client.get_token({"state" => "abc123"}) # rubocop:disable Style/BracesAroundHashParameters
        }.not_to raise_error
      end
    end
  end

  describe "#revoke_token" do
    let(:token) { "banana-foster" }

    context "with token string" do
      it "makes request with token param" do
        expect {
          instance.revoke_token(token)
        }.not_to raise_error
      end

      it "has status 200" do
        expect(instance.revoke_token(token).status).to eq(200)
      end
    end

    context "with token_type_hint" do
      it "makes request with token_type_hint param" do
        expect {
          instance.revoke_token(token, "access_token")
        }.not_to raise_error
      end

      it "has status 200" do
        expect(instance.revoke_token(token, "access_token").status).to eq(200)
      end
    end

    context "with additional params" do
      it "merges additional params" do
        expect {
          instance.revoke_token(token, nil, extra: "param")
        }.not_to raise_error
      end

      it "warns once per client when token_method is omitted and preserves query-string default" do
        client = stubbed_client do |stub|
          stub.post("/oauth/revoke") do |req|
            expect(req.params["token"]).to eq(token)
            expect(req.params["token_type_hint"]).to eq("access_token")
            expect(req.body).to be_empty

            [200, {"Content-Type" => "application/json"}, ""]
          end
        end

        expect {
          client.revoke_token(token, "access_token")
        }.to output(/revoke_token.*deprecated.*v2\.2\.0/).to_stderr

        expect {
          client.revoke_token(token, "access_token")
        }.not_to output.to_stderr
      end

      it "submits params in request body without warning when token_method is :post" do
        client = stubbed_client do |stub|
          stub.post("/oauth/revoke") do |req|
            expect(req.body[:token]).to eq(token)
            expect(req.params).to be_empty

            [200, {"Content-Type" => "application/json"}, ""]
          end
        end

        expect {
          client.revoke_token(token, "access_token", token_method: :post)
        }.not_to output.to_stderr
      end

      it "silences the warning when token_method is explicitly :post_with_query_string" do
        client = stubbed_client do |stub|
          stub.post("/oauth/revoke") do |req|
            expect(req.params["token"]).to eq(token)
            expect(req.body).to be_empty

            [200, {"Content-Type" => "application/json"}, ""]
          end
        end

        expect {
          client.revoke_token(token, nil, token_method: :post_with_query_string)
        }.not_to output.to_stderr
      end

      it "honors string key 'token_method' without mutating caller params or warning" do
        client = stubbed_client do |stub|
          stub.post("/oauth/revoke") do |req|
            expect(req.body[:token]).to eq(token)
            expect(req.params).to be_empty

            [200, {"Content-Type" => "application/json"}, ""]
          end
        end

        caller_params = {"token_method" => :post}
        expect {
          client.revoke_token(token, nil, caller_params)
        }.not_to output.to_stderr
        expect(caller_params).to eq({"token_method" => :post})
      end

      it "has status 200" do
        expect(instance.revoke_token(token, nil, extra: "param").status).to eq(200)
      end
    end

    context "with block" do
      it "passes block to request" do
        expect {
          instance.revoke_token(token) do |_req|
            puts "Hello from the other side"
          end
        }.not_to raise_error
      end

      it "has status 200" do
        expect(
          instance.revoke_token(token) do |_req|
            puts "Hello there"
          end.status
        ).to eq(200)
      end

      it "executes block" do
        @apple = 0
        instance.revoke_token(token) do |_req|
          @apple += 1
        end
        expect(@apple).to eq(1)
      end
    end
  end

  it "instantiates an HTTP Method with this client" do
    expect(subject.http_method).to be_a(Symbol)
  end

  it "instantiates an AuthCode strategy with this client" do
    expect(subject.auth_code).to be_a(OAuth2::Strategy::AuthCode)
  end

  it "instantiates an Implicit strategy with this client" do
    expect(subject.implicit).to be_a(OAuth2::Strategy::Implicit)
  end

  context "with SSL options" do
    subject do
      cli = described_class.new("abc", "def", site: "https://api.example.com", ssl: {ca_file: "foo.pem"})
      cli.connection = Faraday.new(cli.site, cli.options[:connection_opts]) do |b|
        b.adapter :test
      end
      cli
    end

    it "passes the SSL options along to Faraday::Connection#ssl" do
      expect(subject.connection.ssl.fetch(:ca_file)).to eq("foo.pem")
    end
  end

  context "without a connection-configuration block" do
    subject do
      described_class.new("abc", "def", site: "https://api.example.com")
    end

    it "applies default faraday middleware to the connection" do
      expect(subject.connection.builder.handlers).to include(Faraday::Request::UrlEncoded)
    end
  end

  describe "#inspect" do
    it "filters out the @secret value" do
      expect(subject.inspect).to include("@secret=[FILTERED]")
    end
  end

  context "when using Faraday::FlatParamsEncoder" do
    before do
      skip("Faraday::FlatParamsEncoder not available in this Faraday version") unless defined?(Faraday::FlatParamsEncoder)
    end

    it "does not discard repeated params and encodes them as flat keys" do
      client = stubbed_client(connection_opts: {request: {params_encoder: Faraday::FlatParamsEncoder}}) do |stub|
        stub.get("/v1/orders") do |env|
          # Query string should contain two repeated filter keys with encoded operators
          qs = env.url.query.to_s
          expect(qs).to include("filter=order.clientCreatedTime%3E1445006997000")
          expect(qs).to include("filter=order.clientCreatedTime%3C1445611797000")
          # Ensure both occurrences exist (not collapsed)
          expect(qs.scan(/\bfilter=/).size).to be >= 2
          [200, {"Content-Type" => "application/json"}, JSON.dump({ok: true})]
        end
      end

      token = OAuth2::AccessToken.new(client, "token123")
      token.get(
        "/v1/orders",
        params: {
          filter: [
            "order.clientCreatedTime>1445006997000",
            "order.clientCreatedTime<1445611797000",
          ],
        }
      )
    end
  end

  def stubbed_client(params = {}, &stubs)
    params = {site: "https://api.example.com"}.merge(params)
    OAuth2::Client.new("abc", "def", params) do |builder|
      builder.adapter :test, &stubs
    end
  end

  # Like stubbed_client, but with :url_encoded as in the default connection
  # and the client secret sent in the request body.
  def debug_logging_client(params = {}, &stubs)
    params = {site: "https://api.example.com", auth_scheme: :request_body}.merge(params)
    OAuth2::Client.new("abc", "the-client-secret", params) do |builder|
      builder.request :url_encoded
      builder.adapter :test, &stubs
    end
  end
end
