require 'rails_helper'

RSpec.describe UserAnswer, type: :model do
  describe '.diagnose!' do
    let(:user) { create(:user) }
    # :art_style の name は「リアル系」固定で、別のテストと一意制約がぶつかるため名前を渡す
    let(:realistic) { create(:art_style, name: '診断リアル') }
    let(:moe) { create(:art_style, name: '診断萌え') }

    before { create(:profile, user:) }

    # 選択肢を1つ作り、絵柄に ChoiceArtStyle を1件（1点）紐づける
    def choice_linked_to(art_style)
      create(:choice).tap do |choice|
        create(:choice_art_style, choice:, art_style:)
      end
    end

    context 'when one art style has the highest score' do
      # 最高得点の絵柄がプロフィールと result に入り、tied_styles は空になる
      it 'saves the top art style on the user profile' do
        top = choice_linked_to(realistic)
        another_top = choice_linked_to(realistic)
        low = choice_linked_to(moe)

        result = described_class.diagnose!(
          user:,
          choice_ids: [top.id, another_top.id, low.id]
        )

        expect(user.profile.reload.art_style).to eq(realistic)
        expect(result.art_style).to eq(realistic)
        expect(result.tied_styles).to be_empty
      end
    end

    context 'when the top scores are tied' do
      # 同点なら result とプロフィールは「その他」になり、tied_styles に同点の絵柄が入る
      let!(:other_style) { ArtStyle.find_by(name: 'その他') || create(:art_style, name: 'その他') }

      it 'returns other_style and the tied art styles' do
        result = described_class.diagnose!(
          user:,
          choice_ids: [choice_linked_to(realistic).id, choice_linked_to(moe).id]
        )

        expect(result.art_style).to eq(other_style)
        expect(result.tied_styles).to match_array([realistic, moe])
        expect(user.profile.reload.art_style).to eq(other_style)
      end
    end

    context 'when the same user is diagnosed again' do
      # 前回の UserAnswer は消え、新しい回答だけが残る
      it 'replaces the previous answers with only the new ones' do
        previous_ids = [choice_linked_to(realistic).id, choice_linked_to(moe).id]
        current = choice_linked_to(realistic)

        described_class.diagnose!(user:, choice_ids: previous_ids)
        described_class.diagnose!(user:, choice_ids: [current.id])

        expect(UserAnswer.where(user:).pluck(:choice_id)).to contain_exactly(current.id)
      end
    end

    context 'when an invalid choice_id is given' do
      # 途中で失敗したら、前回の回答が消えずに残る
      it 'keeps the previous answers' do
        old = choice_linked_to(realistic)
        described_class.diagnose!(user:, choice_ids: [old.id])
    
        expect do
          described_class.diagnose!(user:, choice_ids: [0])
        end.to raise_error(ActiveRecord::RecordInvalid)
    
        expect(UserAnswer.where(user:).pluck(:choice_id)).to contain_exactly(old.id)
      end
    end
  end
end
