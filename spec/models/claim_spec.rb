require "rails_helper"

RSpec.describe Claim, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:item).counter_cache(true) }
    it { is_expected.to belong_to(:user).optional }
    it { is_expected.to have_one(:wishlist).through(:item) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:claimer_name) }
    it { is_expected.to validate_length_of(:claimer_name).is_at_least(1).is_at_most(100) }
    it { is_expected.to validate_length_of(:note).is_at_most(500) }

    describe "user_or_session_present" do
      it "is invalid without user_id or session_id" do
        claim = build(:claim, user_id: nil, session_id: nil)
        expect(claim).not_to be_valid
        expect(claim.errors[:base]).to include("Either user or session must be present")
      end

      it "is valid with user_id" do
        claim = build(:claim, :authenticated)
        expect(claim).to be_valid
      end

      it "is valid with session_id" do
        claim = build(:claim, session_id: "abc123")
        expect(claim).to be_valid
      end
    end

    describe "item_not_fully_claimed" do
      it "is invalid when item is fully claimed" do
        item = create(:item, :fully_claimed)
        claim = build(:claim, item: item)
        expect(claim).not_to be_valid
        expect(claim.errors[:base]).to include("Item is already fully claimed")
      end

      it "is valid when item has available quantity" do
        item = create(:item, quantity: 3, claims_count: 1)
        claim = build(:claim, item: item)
        expect(claim).to be_valid
      end
    end
  end

  describe "scopes" do
    describe ".recent_first" do
      let!(:old_claim) { create(:claim, created_at: 2.days.ago) }
      let!(:new_claim) { create(:claim, created_at: 1.day.ago) }

      it "orders claims by created_at descending" do
        claims = described_class.recent_first
        expect(claims.to_a).to eq([new_claim, old_claim])
      end
    end

    describe ".by_user" do
      let(:user) { create(:user) }
      let!(:user_claim) { create(:claim, :authenticated, user: user) }
      let!(:other_claim) { create(:claim) }

      it "returns claims for the specified user" do
        claims = described_class.by_user(user)
        expect(claims).to include(user_claim)
        expect(claims).not_to include(other_claim)
      end
    end

    describe ".by_session" do
      let!(:session_claim) { create(:claim, session_id: "session123") }
      let!(:other_claim) { create(:claim, session_id: "session456") }

      it "returns claims for the specified session" do
        claims = described_class.by_session("session123")
        expect(claims).to include(session_claim)
        expect(claims).not_to include(other_claim)
      end
    end
  end

  describe "#editable_by?" do
    context "with authenticated claim" do
      let(:user) { create(:user) }
      let(:claim) { create(:claim, :authenticated, user: user) }

      it "returns true for the owning user" do
        expect(claim.editable_by?(user)).to be true
      end

      it "returns false for a different user" do
        other_user = create(:user)
        expect(claim.editable_by?(other_user)).to be false
      end

      it "returns false for a session_id" do
        expect(claim.editable_by?("session123")).to be false
      end
    end

    context "with anonymous claim" do
      let(:claim) { create(:claim, session_id: "session123") }

      it "returns true for the matching session_id" do
        expect(claim.editable_by?("session123")).to be true
      end

      it "returns false for a different session_id" do
        expect(claim.editable_by?("session456")).to be false
      end

      it "returns false for a user" do
        user = create(:user)
        expect(claim.editable_by?(user)).to be false
      end
    end
  end

  describe "#anonymous?" do
    it "returns true when session_id is present" do
      claim = build(:claim, session_id: "session123")
      expect(claim.anonymous?).to be true
    end

    it "returns false when session_id is nil" do
      claim = build(:claim, :authenticated)
      expect(claim.anonymous?).to be false
    end
  end

  describe "#authenticated?" do
    it "returns true when user_id is present" do
      claim = build(:claim, :authenticated)
      expect(claim.authenticated?).to be true
    end

    it "returns false when user_id is nil" do
      claim = build(:claim, session_id: "session123")
      expect(claim.authenticated?).to be false
    end
  end

  describe "counter cache" do
    it "updates item claims_count when claim is created" do
      item = create(:item)
      expect {
        create(:claim, item: item)
      }.to change { item.reload.claims_count }.from(0).to(1)
    end

    it "updates item claims_count when claim is destroyed" do
      claim = create(:claim)
      item = claim.item
      expect {
        claim.destroy
      }.to change { item.reload.claims_count }.by(-1)
    end
  end
end
