require "test_helper"

class PagesControllerTest < ActionDispatch::IntegrationTest
  test "services page shows prices" do
    get root_path
    assert_response :success
    assert_select "html[lang=cs]"
    assert_select "h1", /Technika je moje starost/
    assert_select ".price-card__price", text: "od 5 490 Kč"
    assert_select ".price-card__price", text: "od 1 500 Kč"
    assert_select ".price-card__price", text: "100–400 Kč"
    assert_select ".price-card__badge", text: "dodání do týdne"
    assert_select "a[aria-current=page]", text: "Služby a ceník"
    assert_select "title", /Ostrava/
    json = JSON.parse(css_select("script[type='application/ld+json']").first.text)
    assert_equal "Ostrava-Poruba", json.dig("address", "addressLocality")
  end

  test "process page shows four steps" do
    get tvorba_webu_path
    assert_response :success
    assert_select ".timeline > li", 4
  end

  test "privacy page is linked from the footer and the contact form" do
    get ochrana_udaju_path
    assert_response :success
    assert_select "h1", /Zásady zpracování osobních údajů/
    get kontakt_path
    assert_select "footer a[href=?]", ochrana_udaju_path
    assert_select ".form-note a[href=?]", ochrana_udaju_path
  end

  test "sitemap lists all pages" do
    get sitemap_path
    assert_response :success
    assert_includes response.body, "https://webovna.eu/tvorba-webu"
    assert_includes response.body, "https://webovna.eu/kontakt"
  end
end
