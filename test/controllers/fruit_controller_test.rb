require "test_helper"

class FruitControllerTest < ActionDispatch::IntegrationTest
  setup do
    @apple = fruits(:apple)
    @banana = fruits(:banana)
    @orange = fruits(:orange)
    @strawberry = fruits(:strawberry)
    @grape = fruits(:grape)
  end

  # HTML format tests
  test "should get index as HTML" do
    get fruit_path
    assert_response :success
    assert_select "h1", "Fruit"
    assert_select "#fruit-list li", 5
  end

  test "should render fruits in HTML format" do
    get fruit_path
    assert_response :success

    assert_select "#fruit-list li", text: /Apple/
    assert_select "#fruit-list li", text: /Banana/
    assert_select "#fruit-list li", text: /Orange/
  end

  test "should get index as JSON" do
    get fruit_path, params: {}, headers: { "Accept" => "application/json" }
    assert_response :success
    assert_equal "application/json; charset=utf-8", response.content_type

    json_response = JSON.parse(response.body)
    assert json_response.key?("value")
    assert_equal 5, json_response["value"].length
  end

  test "should return correct JSON structure" do
    get fruit_path, params: {}, headers: { "Accept" => "application/json" }

    json_response = JSON.parse(response.body)
    fruit = json_response["value"].first

    assert fruit.key?("name")
    assert fruit.key?("colors")
    assert fruit.key?("in_season")
  end

  test "should filter by color" do
    get fruit_path, params: { color: "red" }, headers: { "Accept" => "application/json" }

    json_response = JSON.parse(response.body)
    fruit_names = json_response["value"].map { |f| f["name"] }

    assert_includes fruit_names, "Apple"
    assert_includes fruit_names, "Strawberry"
    assert_not_includes fruit_names, "Banana"
  end

  test "should filter by color case insensitive" do
    get fruit_path, params: { color: "RED" }, headers: { "Accept" => "application/json" }

    json_response = JSON.parse(response.body)
    fruit_names = json_response["value"].map { |f| f["name"] }

    assert_includes fruit_names, "Apple"
    assert_includes fruit_names, "Strawberry"
  end

  test "should return all fruits when color is blank" do
    get fruit_path, params: { color: "" }, headers: { "Accept" => "application/json" }

    json_response = JSON.parse(response.body)
    assert_equal 5, json_response["value"].length
  end

  test "should return nil value when color not found" do
    get fruit_path, params: { color: "blue" }, headers: { "Accept" => "application/json" }

    json_response = JSON.parse(response.body)
    assert_nil json_response["value"]
  end  # Filter tests - In Season
  test "should filter by in_season true" do
    get fruit_path, params: { in_season: "true" }, headers: { "Accept" => "application/json" }

    json_response = JSON.parse(response.body)
    fruit_names = json_response["value"].map { |f| f["name"] }

    assert_includes fruit_names, "Apple"
    assert_includes fruit_names, "Banana"
    assert_includes fruit_names, "Grape"
    assert_not_includes fruit_names, "Orange"
    assert_not_includes fruit_names, "Strawberry"
  end

  test "should filter by in_season false" do
    get fruit_path, params: { in_season: "false" }, headers: { "Accept" => "application/json" }

    json_response = JSON.parse(response.body)
    fruit_names = json_response["value"].map { |f| f["name"] }

    assert_includes fruit_names, "Orange"
    assert_includes fruit_names, "Strawberry"
    assert_not_includes fruit_names, "Apple"
    assert_not_includes fruit_names, "Banana"
  end

  test "should return all fruits when in_season is blank" do
    get fruit_path, params: { in_season: "" }, headers: { "Accept" => "application/json" }

    json_response = JSON.parse(response.body)
    assert_equal 5, json_response["value"].length
  end

  # Filter tests - Name
  test "should filter by name" do
    get fruit_path, params: { name: "app" }, headers: { "Accept" => "application/json" }

    json_response = JSON.parse(response.body)
    fruit_names = json_response["value"].map { |f| f["name"] }

    assert_includes fruit_names, "Apple"
    assert_equal 1, json_response["value"].length
  end

  test "should filter by name case insensitive" do
    get fruit_path, params: { name: "APP" }, headers: { "Accept" => "application/json" }

    json_response = JSON.parse(response.body)
    fruit_names = json_response["value"].map { |f| f["name"] }

    assert_includes fruit_names, "Apple"
  end

  test "should filter by partial name match" do
    get fruit_path, params: { name: "ape" }, headers: { "Accept" => "application/json" }

    json_response = JSON.parse(response.body)
    fruit_names = json_response["value"].map { |f| f["name"] }

    assert_includes fruit_names, "Grape"
    assert_equal 1, json_response["value"].length
  end

  test "should return all fruits when name is blank" do
    get fruit_path, params: { name: "" }, headers: { "Accept" => "application/json" }

    json_response = JSON.parse(response.body)
    assert_equal 5, json_response["value"].length
  end

  test "should return nil value when name not found" do
    get fruit_path, params: { name: "kiwi" }, headers: { "Accept" => "application/json" }

    json_response = JSON.parse(response.body)
    assert_nil json_response["value"]
  end  # Multiple filters
  test "should filter by multiple parameters" do
    get fruit_path,
        params: { color: "red", in_season: "true" },
        headers: { "Accept" => "application/json" }

    json_response = JSON.parse(response.body)
    fruit_names = json_response["value"].map { |f| f["name"] }

    assert_includes fruit_names, "Apple"
    assert_not_includes fruit_names, "Strawberry"
    assert_not_includes fruit_names, "Banana"
    assert_equal 1, json_response["value"].length
  end

  test "should filter by all three parameters" do
    get fruit_path,
        params: { color: "green", in_season: "true", name: "app" },
        headers: { "Accept" => "application/json" }

    json_response = JSON.parse(response.body)
    fruit_names = json_response["value"].map { |f| f["name"] }

    assert_includes fruit_names, "Apple"
    assert_equal 1, json_response["value"].length
  end

  test "should handle no results gracefully" do
    get fruit_path,
        params: { color: "blue", in_season: "true", name: "nonexistent" },
        headers: { "Accept" => "application/json" }

    json_response = JSON.parse(response.body)
    assert_nil json_response["value"]
  end

  test "should return nil value when no fruits match" do
    Fruit.delete_all

    get fruit_path, headers: { "Accept" => "application/json" }

    json_response = JSON.parse(response.body)
    assert_nil json_response["value"]
  end

  test "should handle HTML requests with filters" do
    get fruit_path, params: { color: "red" }
    assert_response :success
    assert_select "h1", "Fruit"

    # Check that filter values are preserved in form
    assert_select "input[name='color'][value='red']"
  end

  test "should preserve filter parameters in HTML form" do
    get fruit_path, params: { color: "red", in_season: "true", name: "apple" }
    assert_response :success

    assert_select "input[name='color'][value='red']"
    assert_select "select[name='in_season'] option[selected]", text: "In season"
    assert_select "input[name='name'][value='apple']"
  end
end
