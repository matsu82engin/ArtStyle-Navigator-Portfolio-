<template>
  <v-container class="fill-height" fluid>
    <v-row align="center" justify="center">
      <v-col cols="12" sm="8" md="6" class="text-center">

        <!-- 一つの絵柄が選ばれた時 -->
        <template v-if="!isTied">
          <p class="text-h6 grey--text text--darken-2 mb-2">診断の結果...</p>
          <h1
            class="text-h3 font-weight-black orange--text text--darken-2 mb-4"
            style="text-shadow: 2px 2px 0px rgba(0, 0, 0, 0.12);"
          >
            {{ result }}
          </h1>
          <p class="text-body-1 grey--text text--darken-2 mb-8">
            が、あなたの好きな絵柄だとわかりました！
          </p>

          <v-img
            v-if="thumbnailUrl"
            :src="thumbnailUrl"
            :alt="`${result}のイメージ画像`"
            max-width="500"
            class="mx-auto mb-8"
          />
        </template>

        <!-- 複数の絵柄が選ばれた場合(2つ以上) -->
        <template v-else>
          <p class="text-h6 grey--text text--darken-2 mb-2">診断の結果..</p>
          <h1 class="text-h3 font-weight-black orange--text text--darken-2 mb-4"
            style="text-shadow: 2px 2px 0px rgba(0, 0, 0, 0.12);">
            {{ tiedStyles.join(' と ') }}
          </h1>
          <p class="text-body-1 grey--text text--darken-2 mb-8">
            なんと！ 複数の絵柄を魅力に感じているようです。個性的なセンスの絵が描けそう！
          </p>

          <v-row justify="center" class="mb-8">
            <v-col
              v-for="style in tiedImages"
              :key="style.name"
              cols="6"
              sm="5"
            >
              <v-img
                v-if="style.thumbnail_url"
                :src="style.thumbnail_url"
                :alt="`${style.name}のイメージ画像`"
              />
              <p class="text-caption mt-1">{{ style.name }}</p>
            </v-col>
          </v-row>
        </template>

        <!-- ボタン -->
        <div class="d-flex justify-center">
          <v-btn
            outlined
            color="primary"
            rounded
            class="mr-4"
            @click="retryDiagnosis"
          >
            もう一度診断する
          </v-btn>
          <v-btn
            color="primary"
            rounded
            :to="{ name: 'artStyleMain' }"
          >
            ホームへ戻る
          </v-btn>
        </div>

      </v-col>
    </v-row>
  </v-container>
</template>

<script>
export default {
  layout: 'logged-in',

  computed: {
    result() {
      return this.$store.state.quiz.result
    },
    tiedStyles() {
      return this.$store.state.quiz.tiedStyles
    },
    isTied() {
      return this.tiedStyles.length > 0
    },
    thumbnailUrl() {
      return this.$store.state.quiz.thumbnailUrl
    },
    tiedImages() {
      return this.$store.state.quiz.tiedImages
    }
  },

  created() {
    // 結果がない場合はトップに戻す(直接アクセスはさせない)
    if (!this.result) {
      this.$router.push('/diagnosis')
    }
  },

  methods: {
    retryDiagnosis() {
      this.$store.dispatch('quiz/resetQuiz')
      this.$router.push('/diagnosis')
    }
  }
}
</script>
