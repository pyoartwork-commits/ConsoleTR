using System.Net;
using System.Text;
using ConsoleTR.Core;

public class DeepLTests
{
    private static readonly Uri Endpoint = new("http://localhost:9/v2/translate");
    private static HttpResponseMessage Json(string json, HttpStatusCode code = HttpStatusCode.OK) =>
        new(code) { Content = new StringContent(json, Encoding.UTF8, "application/json") };
    private static HttpResponseMessage Ok(string text) => Json($$"""{"translations":[{"detected_source_language":"EN","text":"{{text}}"}]}""");

    [Fact]
    public void KeyChoosesTheHostAndMustNotBeEmpty()
    {
        Assert.Equal("api-free.deepl.com", new DeepLTranslator("abc:fx").Endpoint.Host);
        Assert.Equal("api.deepl.com", new DeepLTranslator("abc").Endpoint.Host);
        Assert.Contains("anahtarını girin", Assert.Throws<TranslationException>(() => new DeepLTranslator("  ")).Message);
    }

    [Fact]
    public async Task SpeakerLabelIsKeptAndNotSent()
    {
        string? authorization = null;
        var handler = new StubHandler(request => { authorization = request.Headers.GetValues("Authorization").Single(); return Ok("Arabaya bin."); });
        var deepl = new DeepLTranslator("test-key:fx", "Lamar", new HttpClient(handler), Endpoint);
        Assert.Equal("Lamar: Arabaya bin.", await deepl.TranslateAsync("Lamar: Get in the car.", default));
        Assert.Equal("DeepL-Auth-Key test-key:fx", authorization);
        string body = handler.Bodies.Single();
        Assert.Contains("\"text\":[\"Get in the car.\"]", body);
        Assert.Contains("\"target_lang\":\"TR\"", body);
        Assert.Contains("\"formality\":\"prefer_less\"", body);
        Assert.Contains("Lamar", body);
    }

    [Theory]
    [InlineData(HttpStatusCode.Forbidden, "anahtarı geçersiz")]
    [InlineData((HttpStatusCode)456, "karakter sınırı doldu")]
    public async Task ErrorsTellTheUserWhatToDo(HttpStatusCode code, string fragment)
    {
        var deepl = new DeepLTranslator("k", http: new HttpClient(new StubHandler(_ => Json("{}", code))), endpoint: Endpoint);
        Assert.Contains(fragment, (await Assert.ThrowsAsync<TranslationException>(() => deepl.TranslateAsync("Follow me.", default))).Message);
    }

    [Fact]
    public async Task RateLimitIsRetriedThreeTimesAtMost()
    {
        var replies = new Queue<HttpResponseMessage>([Json("{}", HttpStatusCode.TooManyRequests), Ok("Beni takip et.")]);
        var handler = new StubHandler(_ => replies.Dequeue());
        var deepl = new DeepLTranslator("k", http: new HttpClient(handler), endpoint: Endpoint);
        Assert.Equal("Beni takip et.", await deepl.TranslateAsync("Follow me.", default));
        Assert.Equal(2, handler.Bodies.Count);

        var limited = new StubHandler(_ => Json("{}", HttpStatusCode.TooManyRequests));
        deepl = new DeepLTranslator("k", http: new HttpClient(limited), endpoint: Endpoint);
        Assert.Contains("HTTP 429", (await Assert.ThrowsAsync<TranslationException>(() => deepl.TranslateAsync("Follow me.", default))).Message);
        Assert.Equal(3, limited.Bodies.Count);
    }
}
