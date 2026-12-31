# frozen_string_literal: true

RSpec.describe Satee::OpenFeature::Provider::Targeting do
  def self.one_of(attribute, *values)
    {"in" => [{"var" => attribute}, values]}
  end

  def self.contains(attribute, *values)
    {"some" => [{"merge" => [{"var" => attribute}]}, {"or" => values.map { |value| {"===" => [{"var" => ""}, value]} }}]}
  end

  def rule(kind, attribute, *values)
    Satee::OpenFeature::Provider::Rule.new(kind:, attribute:, values: values.to_set)
  end

  def one_of(...) = self.class.one_of(...)

  def contains(...) = self.class.contains(...)

  rollout = {"fractional" => [["on", 10], ["off", 90]]}
  pro = one_of("plan", "pro")

  it "reads a rollout as a share without rules" do
    expect(described_class.parse(rollout)).to have_attributes(rules: [], share: 10)
  end

  it "reads both kinds of rule in order, and no share when everyone else is off" do
    targeting = described_class.parse({"if" => [one_of("plan", "pro", "team"), "on", contains("groups", "beta"), "on", nil]})

    expect(targeting).to have_attributes(
      rules: [rule(:one_of, "plan", "pro", "team"), rule(:contains, "groups", "beta")], share: nil
    )
  end

  it "reads the share of the rollout that follows the rules" do
    expect(described_class.parse({"if" => [pro, "on", rollout]})).to have_attributes(rules: [rule(:one_of, "plan", "pro")], share: 10)
  end

  it "keeps a repeated value once" do
    expect(described_class.parse({"if" => [one_of("plan", "pro", "pro"), "on", nil]}).rules).to eq([rule(:one_of, "plan", "pro")])
  end

  it "accepts an attribute name of 64 characters" do
    expect(described_class.parse({"if" => [one_of("a" * 64, "pro"), "on", nil]})).not_to be_nil
  end

  {
    "null" => nil,
    "an empty object" => {},
    "another operator" => {"==" => [{"var" => "plan"}, "pro"]},
    "a key next to if" => {"if" => [pro, "on", nil], "fractional" => []},
    "no rules" => {"if" => [nil]},
    "no last element" => {"if" => [pro, "on"]},
    "a last element other than null or a rollout" => {"if" => [pro, "on", "off"]},
    "a rollout that does not add up to 100" => {"if" => [pro, "on", {"fractional" => [["on", 10], ["off", 80]]}]},
    "a rule that gives off" => {"if" => [pro, "off", nil]},
    "a second rule it cannot read" => {"if" => [pro, "on", true, "on", nil]},
    "a key next to a condition" => {"if" => [pro.merge("some" => []), "on", nil]},
    "no values" => {"if" => [one_of("plan"), "on", nil]},
    "an empty value" => {"if" => [one_of("plan", ""), "on", nil]},
    "a number among the values" => {"if" => [one_of("plan", "pro", 5), "on", nil]},
    "a string in place of the values" => {"if" => [{"in" => [{"var" => "plan"}, "pro"]}, "on", nil]},
    "a var with a default" => {"if" => [{"in" => [{"var" => ["plan", "pro"]}, ["pro"]]}, "on", nil]},
    "contains without values" => {"if" => [contains("groups"), "on", nil]},
    "contains with a number among the values" => {"if" => [contains("groups", "beta", 5), "on", nil]},
    "contains that compares another variable" =>
      {"if" => [{"some" => [{"merge" => [{"var" => "groups"}]}, {"or" => [{"===" => [{"var" => "x"}, "beta"]}]}]}, "on", nil]},
    "contains without merge" =>
      {"if" => [{"some" => [{"var" => "groups"}, {"or" => [{"===" => [{"var" => ""}, "beta"]}]}]}, "on", nil]}
  }.each do |description, targeting|
    it "refuses #{description}" do
      expect(described_class.parse(targeting)).to be_nil
    end
  end

  ["", "1plan", "user.plan", "plan\n", "plán", "a" * 65, "a\xff", 5].each do |name|
    it "refuses the attribute name #{name.inspect}" do
      expect(described_class.parse({"if" => [one_of(name, "pro"), "on", nil]})).to be_nil
    end
  end
end
