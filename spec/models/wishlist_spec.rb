require "rails_helper"

RSpec.describe Wishlist, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:user).optional }
    it { is_expected.to have_many(:items).dependent(:destroy) }
    it { is_expected.to have_many(:claims).through(:items) }
  end

  describe "validations" do
    subject { build(:wishlist) }

    it { is_expected.to validate_presence_of(:title) }
    it { is_expected.to validate_length_of(:title).is_at_least(1).is_at_most(200) }
    it { is_expected.to validate_length_of(:description).is_at_most(2000) }
    it { is_expected.to validate_presence_of(:slug) }
    it { is_expected.to validate_uniqueness_of(:slug) }
    it { is_expected.to allow_value("abc123-_XYZ").for(:slug) }
    it { is_expected.not_to allow_value("abc 123").for(:slug) }
    it { is_expected.not_to allow_value("abc@123").for(:slug) }
    it { is_expected.to validate_presence_of(:ownership_token_digest) }
  end

  describe "callbacks" do
    describe "#generate_slug" do
      it "generates a unique slug on creation" do
        wishlist = build(:wishlist, slug: nil)
        expect(wishlist.slug).to be_nil
        wishlist.valid?
        expect(wishlist.slug).to be_present
        expect(wishlist.slug).to match(/\A[a-zA-Z0-9_-]+\z/)
      end

      it "does not overwrite an existing slug" do
        wishlist = build(:wishlist, slug: "custom-slug")
        wishlist.valid?
        expect(wishlist.slug).to eq("custom-slug")
      end

      it "generates unique slugs for multiple wishlists" do
        wishlist1 = create(:wishlist)
        wishlist2 = create(:wishlist)
        expect(wishlist1.slug).not_to eq(wishlist2.slug)
      end
    end

    describe "#generate_ownership_token" do
      it "generates an ownership token on creation" do
        wishlist = build(:wishlist)
        expect(wishlist.ownership_token_digest).to be_nil
        wishlist.valid?
        expect(wishlist.ownership_token_digest).to be_present
      end

      it "stores the plaintext token in an accessor" do
        wishlist = build(:wishlist)
        wishlist.valid?
        expect(wishlist.plaintext_ownership_token).to be_present
        expect(wishlist.plaintext_ownership_token).to be_a(String)
        expect(wishlist.plaintext_ownership_token.length).to be > 20
      end

      it "does not overwrite an existing ownership token" do
        wishlist = build(:wishlist)
        wishlist.ownership_token = "existing-token"
        original_digest = wishlist.ownership_token_digest
        wishlist.valid?
        expect(wishlist.ownership_token_digest).to eq(original_digest)
      end
    end
  end

  describe "#password_protected?" do
    it "returns false when no password is set" do
      wishlist = build(:wishlist)
      expect(wishlist.password_protected?).to be false
    end

    it "returns true when a password is set" do
      wishlist = build(:wishlist, :with_password)
      expect(wishlist.password_protected?).to be true
    end
  end

  describe "#verify_password" do
    let(:wishlist) { build(:wishlist, :with_password) }

    it "returns false when wishlist is not password protected" do
      unprotected_wishlist = build(:wishlist)
      expect(unprotected_wishlist.verify_password("anypassword")).to be false
    end

    it "returns true for correct password" do
      expect(wishlist.verify_password("securepassword123")).to be_truthy
    end

    it "returns false for incorrect password" do
      expect(wishlist.verify_password("wrongpassword")).to be false
    end
  end

  describe "#verify_ownership_token" do
    it "returns true for correct ownership token" do
      wishlist = create(:wishlist)
      token = wishlist.plaintext_ownership_token
      expect(wishlist.verify_ownership_token(token)).to be_truthy
    end

    it "returns false for incorrect ownership token" do
      wishlist = create(:wishlist)
      expect(wishlist.verify_ownership_token("wrong-token")).to be false
    end
  end

  describe "counter cache" do
    it "updates items_count when items are added" do
      wishlist = create(:wishlist)
      expect {
        create(:item, wishlist: wishlist)
      }.to change { wishlist.reload.items_count }.from(0).to(1)
    end

    it "updates items_count when items are removed" do
      wishlist = create(:wishlist, :with_items)
      item = wishlist.items.first
      expect {
        item.destroy
      }.to change { wishlist.reload.items_count }.by(-1)
    end
  end
end
