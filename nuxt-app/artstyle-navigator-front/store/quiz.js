export const state = () => ({
  questions: [],
  currentIndex: 0,
  answers: [],
  result: null,
  thumbnailUrl: null,
  tiedStyles: [],
  tiedImages: [] 
})

export const getters = {
  // 現在の質問を返す
  currentQuestion: (state) => {
    return state.questions[state.currentIndex] || null
  },
  // 全問回答済みかどうか
  isFinished: (state) => {
    return state.answers.length === state.questions.length
      && state.questions.length > 0
  },
  // 進捗（例：3/7）
  progress: (state) => {
    return {
      current: state.currentIndex + 1,
      total: state.questions.length
    }
  }
}

export const mutations = {
  setQuestions(state, payload) {
    state.questions = payload
  },
  setCurrentIndex(state, payload) {
    state.currentIndex = payload
  },
  addAnswer(state, choiceId) {
    state.answers.push(choiceId)
  },
  setResult(state, payload) {
    state.result = payload
  },
  setThumbnailUrl(state, payload) {
    state.thumbnailUrl = payload
  },
  setTiedStyles(state, payload) {
    state.tiedStyles = payload
  },
  setTiedImages(state, payload) {
    state.tiedImages = payload
  },
  // 診断リセット用
  resetQuiz(state) {
    state.questions = []
    state.currentIndex = 0
    state.answers = []
    state.result = null
    state.tiedStyles = []
    state.thumbnailUrl = null
    state.tiedImages = []
  }
}

export const actions = {
  // 質問一覧をAPIから取得
  async fetchQuestions({ commit }) {
      const response = await this.$axios.get('/api/v1/questions')
      commit('setQuestions', response.data)
  },
  // 回答を選択して次の問題へ
  selectAnswer({ commit, state }, choiceId) {
    commit('addAnswer', choiceId)
    commit('setCurrentIndex', state.currentIndex + 1)
  },
  // 全回答をAPIに送信して結果を取得
  async submitAndFinish({ commit, state }, choiceId) {
    const response = await this.$axios.post('/api/v1/user_answers', {
      user_answer: {
        choice_ids: [...state.answers, choiceId]
      }
    })
    commit('addAnswer', choiceId)
    commit('setCurrentIndex', state.currentIndex + 1)
    commit('setResult', response.data.art_style)
    commit('setTiedStyles', response.data.tied_styles)
    commit('setThumbnailUrl', response.data.thumbnail_url)
    commit('setTiedImages', response.data.tied_style_images) 
  },
  // 再診断時のリセット
  resetQuiz({ commit }) {
    commit('resetQuiz')
  }
}