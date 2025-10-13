require "rails_helper"

RSpec.describe Item, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:wishlist).counter_cache(true) }
    it { is_expected.to have_many(:claims).dependent(:destroy) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_length_of(:name).is_at_least(1).is_at_most(200) }
    it { is_expected.to validate_length_of(:description).is_at_most(1000) }
    it { is_expected.to validate_presence_of(:quantity) }
    it { is_expected.to validate_numericality_of(:quantity).only_integer.is_greater_than(0) }
    it { is_expected.to validate_numericality_of(:price).is_greater_than(0).allow_nil }

    it "validates URL format" do
      item = build(:item, url: "not-a-url")
      expect(item).not_to be_valid
      expect(item.errors[:url]).to include("must be a valid URL")
    end

    it "allows valid HTTP URLs" do
      item = build(:item, url: "http://example.com/product")
      expect(item).to be_valid
    end

    it "allows valid HTTPS URLs" do
      item = build(:item, url: "https://example.com/product")
      expect(item).to be_valid
    end

    it "allows blank URL" do
      item = build(:item, url: nil)
      expect(item).to be_valid
    end
  end

  describe "enums" do
    it { is_expected.to define_enum_for(:priority).with_values(low: 0, medium: 1, high: 2).with_prefix(true) }

    it "allows setting priority" do
      item = build(:item, priority: :high)
      expect(item.priority_high?).to be true
    end
  end

  describe "scopes" do
    describe ".by_priority" do
      let!(:high_item) { create(:item, priority: :high) }
      let!(:medium_item) { create(:item, priority: :medium) }
      let!(:low_item) { create(:item, priority: :low) }
      let!(:no_priority_item) { create(:item, priority: nil) }

      it "orders items by priority (high to low, with nil last)" do
        items = described_class.by_priority
        expect(items.to_a).to eq([high_item, medium_item, low_item, no_priority_item])
      end
    end

    describe ".available" do
      let!(:available_item) { create(:item, quantity: 3, claims_count: 1) }
      let!(:fully_claimed_item) { create(:item, quantity: 2, claims_count: 2) }

      it "returns items with available quantity" do
        expect(described_class.available).to include(available_item)
        expect(described_class.available).not_to include(fully_claimed_item)
      end
    end

    describe ".fully_claimed" do
      let!(:available_item) { create(:item, quantity: 3, claims_count: 1) }
      let!(:fully_claimed_item) { create(:item, quantity: 2, claims_count: 2) }

      it "returns items with no available quantity" do
        expect(described_class.fully_claimed).to include(fully_claimed_item)
        expect(described_class.fully_claimed).not_to include(available_item)
      end
    end
  end

  describe "#available?" do
    it "returns true when claims_count is less than quantity" do
      item = build(:item, quantity: 3, claims_count: 1)
      expect(item.available?).to be true
    end

    it "returns false when claims_count equals quantity" do
      item = build(:item, quantity: 2, claims_count: 2)
      expect(item.available?).to be false
    end

    it "returns false when claims_count exceeds quantity" do
      item = build(:item, quantity: 2, claims_count: 3)
      expect(item.available?).to be false
    end
  end

  describe "#fully_claimed?" do
    it "returns false when claims_count is less than quantity" do
      item = build(:item, quantity: 3, claims_count: 1)
      expect(item.fully_claimed?).to be false
    end

    it "returns true when claims_count equals quantity" do
      item = build(:item, quantity: 2, claims_count: 2)
      expect(item.fully_claimed?).to be true
    end

    it "returns true when claims_count exceeds quantity" do
      item = build(:item, quantity: 2, claims_count: 3)
      expect(item.fully_claimed?).to be true
    end
  end

  describe "counter cache" do
    it "updates claims_count when claims are added" do
      item = create(:item)
      expect {
        create(:claim, item: item)
      }.to change { item.reload.claims_count }.from(0).to(1)
    end

    it "updates claims_count when claims are removed" do
      item = create(:item, :with_claims)
      claim = item.claims.first
      expect {
        claim.destroy
      }.to change { item.reload.claims_count }.by(-1)
    end

    it "updates wishlist items_count when item is created" do
      wishlist = create(:wishlist)
      expect {
        create(:item, wishlist: wishlist)
      }.to change { wishlist.reload.items_count }.from(0).to(1)
    end
  end
end
