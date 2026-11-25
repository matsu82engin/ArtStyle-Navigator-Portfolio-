# ■ サービス名：絵柄探し

## ■ 本番環境URL： https://portfolio-front-knhv.onrender.com

## ■ 概要
自分の好きな絵柄を探し、その絵柄に特化した画像、使用画材などの情報をユーザー同士で共有できるサービスです。

## ■ アプリ画面（スクリーンショット）

### トップ画面
<img width="800" height="634" alt="PFスクショ_1" src="https://github.com/user-attachments/assets/f155b364-cbbf-4517-aba9-ed3fedf837a7" />

### 絵柄診断機能
<img width="800" height="634" alt="PFスクショ_4" src="https://github.com/user-attachments/assets/437a1e4b-022a-4e68-bd29-d7a7898ff354" />

### 絵柄検索機能
<img width="800" height="634" alt="PFスクショ_5" src="https://github.com/user-attachments/assets/0fbd99b4-ec2b-4600-8548-6c47d76035bf" />

### マイページ・投稿機能
<img width="800" height="634" alt="PFスクショ_3" src="https://github.com/user-attachments/assets/1f366b72-e887-465d-bb20-dc86b3395ba8" />

### メインページ
<img width="800" height="634" alt="PFスクショ_2" src="https://github.com/user-attachments/assets/0632273b-75cd-4462-9e50-1ebc93f56244" />


## ■ 作成背景
私は以前漫画家を目指していたのですが、目指し始めた時は絵が上手くありませんでした。<br>

もちろんうまくなるように努力はするのですが、"どういう風な絵で上手くなりたいのか" ということが、教材やどんな情報サイトにもあまり載っていなかったのを記憶しています。<br>
絵の描き方は人によって違うので、絵を描くのは上手くなったけれど自分の描く絵が自分は好きじゃない、という不思議な現象が身近でしばしば起きていたことがあります。<br>

その現象を少しでも解消し、自分が求める絵柄を探して、その絵柄の描き方や他の人が行っているコツの情報を共有したりする、<br>
絵が上手くなりたい人に向けたアプリケーションを作れたらいいのでは考え、このアプリケーションを作成したいと考えました。


## ■目的
- 絵が上手くなりたい人が、自分の好きな絵で上手くなれるような情報が見れる。
- 自分の絵柄の他の描き方や道具の情報を共有する。
- コツや情報を知ることで、絵を描くモチベーションが上がる


## ■ターゲット
- 自分の好きな絵柄を見つけ、その絵柄で上手くなりたい人
- 自分と同じような絵柄で他の人の描き方やコツを知りたい人
- 他の人がどんな画材道具を使っているか知りたい人


## ■メリット
- 自分の好きな絵で努力ができるようになる。
- その人しか知らないおすすめの描き方のコツや情報が見れる。


## ■工夫した点・技術的な意思決定
**Nuxt（SSR）と devise_token_auth の組み合わせによるリロード時の認証エラー**

### 【原因】
Nuxtの auth モジュールは、リロード時に fetchUser を実行してRails側へユーザー情報を問い合わせます。<br> 
しかし、SSRのリロード直後は処理がブラウザではなく「Nuxtのサーバー（Node.js）」上で実行されます。<br>
そのため、ブラウザの document.cookie を参照する実装では、SSR時のNode.js環境からCookieを取得できず、<br>
Railsが求める認証ヘッダー（access-token や client など）を空のままリクエストを送ってしまうことが原因でした。

### 【試したことと失敗した理由】 
この課題に対して、大きく2つのアプローチを試しました。
1. Axiosのインターセプターでヘッダーを自動付与する
  - js-cookie を使ってリクエスト直前にトークンを差し込もうとしました。
  - 結果： js-cookie は内部でブラウザの **document.cookie を参照する仕組み**です。<br>SSR時（Node.js上）には document オブジェクト自体が存在しないため、Cookieが取得できずヘッダーが空のままとなり、失敗しました。
2. vuex-persistedstate で localStorage からVuexへ復元する
  - トークンを localStorage に保持し、Vuexストアへ復元してヘッダーに載せる方法を試しました。
  - 結果： localStorage もブラウザ専用の領域であるためサーバー上からは参照できません。<br>
  また、Vuexが復元されるタイミングよりも前に auth モジュールの fetchUser がRailsへリクエストを送ってしまうため、タイミング的にも間に合わず失敗しました。

### 【判断】 
原因を掘り下げた結果、本質的な問題は以下の２点だとわかりました。<br>
1. リロード時は documentオブジェクトが存在しないので、Cookies.get ができない。(Cookie にアクセスできない)
2. localStorage や Vuex を使おうとしても、SSR時の処理はNode.js上で実行されるため、<br>ブラウザ専用APIである localStorage を利用できず、Vuex の復元は遅いため認証情報の取得がそもそもできない

SSRのまま解決するには、サーバー側でHTTPリクエストからCookieを解析・引き継ぐような複雑な実装が必要になります。<br>
しかし、今後の保守性・学習コストを天秤にかけた結果、認証方式を崩すのではなく、最初からすべての処理がブラウザ上で完結するSPA構成へ切り替える判断をしました。

SPA構成にすることで認証処理をブラウザ側で実行できるようになり、document.cookie や localStorage から認証情報を取得して、必要な認証ヘッダーを付与できるようになり、無事に認証エラーを解消できました。

### 【学び】 
この経験から、単にエラーメッセージを検索して対処するだけでなく、
「プログラムがどの実行環境（Node.jsかブラウザか）で動いているのか」や「フレームワークのライフサイクル」を意識し、<br>仕様と実装コストのバランスを踏まえて技術構成を選択する重要性を学びました。

## ■認証設計について(トークン管理の見直し)
Nuxt と Rails（devise_token_auth）で認証機能を構築しました。<br>
開発途中でトークン管理の仕様を誤解していたことに後から気づき、認証まわりを見直しました。
経緯と、現在の構成、その判断理由を記載します。

### 【当初の実装】 
devise_token_auth は config.change_headers_on_each_request = true によりリクエストごとにアクセストークンを更新するため、本来リフレッシュトークンの概念がありません。<br>
この仕様を知らずにJWTでリフレッシュトークンを自作しており、
後から気づいた際、せっかく作った機能を活かす方向で change_headers_on_each_request を false にし、<br>
「アクセストークン失効直前にリフレッシュトークンで更新する」独自方式に落とし込みました。

### 【実装後に認識した課題】 
- アクセストークンとリフレッシュトークンの有効期限を同等にしたため、本来の「短寿命化による漏洩リスクを小さくする」を活かせていない<br>
- リフレッシュトークンの値をレスポンスのJSONボディにも含めていたため、vuex-persistedstate 経由で LocalStorage にも重複保持されており、XSS 耐性の観点で改善が必要

### 【見直しの内容（対応済み）】
- 独自のリフレッシュトークン機構（RefreshToken 等）をバックエンド・フロントの両方から削除し、devise_token_auth 標準の仕組みに一本化した
- change_headers_on_each_request を true に戻し、リクエストごとにアクセストークンが更新される標準の動作にした
- トークン関連の値を LocalStorage / Vuex に保持しないようにした
- トークンが無効になった場合（401）は、状態をリセットしてログイン画面へ戻す処理を追加した
- 「バッチリクエスト問題」（同時リクエスト時に、古いトークンで401になる問題）について、<br> 
  複数タブ・連続リクエストを開発環境と本番環境で手動確認し、gem 既定の batch_request_buffer_throttle（5秒）のままで問題が出ないことを確認した

### 【現在の構成と、HttpOnly Cookie を採用しなかった理由】
認証情報は Cookie に保存し、リクエスト時に JavaScript がヘッダーに載せて API に送る方式です。<br>
この Cookie は JavaScript から読めるため、XSS が起きた場合は盗まれる可能性があります。

devise_token_auth の cookie_enabled を使い、サーバーが発行する HttpOnly Cookie にする方法も調べました。<br>
しかし現在は、フロントと API をそれぞれ別のホスティングの標準ドメインで公開しており、ブラウザからは別サイト扱いになってしまいます。<br>
その場合、API が発行する Cookie はサードパーティ Cookie となり、Safari などブラウザによっては、ブロックされてログインできなくなるおそれがあります。<br>
ヘッダー方式ならこの影響を受けないため、現状はこちらを採用しています。

代わりに、次の対策を行っています。
- トークンをリクエストごとに更新し、盗まれたトークンをあとから使い回されにくくしている
- XSS の入口をフロントのコードで確認（v-html / innerHTML などは使っておらず、表示は Vue の自動エスケープに任せている）
- API 側で X-Requested-With を検証し、単純なクロスサイトのリクエストを拒否している（CSRF 対策の一部）

Qiita 技術記事：[Bearer トークン認証と Cookie 認証、どっちを使えばいいの？](https://qiita.com/matsuura_eng/items/8415b4b2da9b63783ffd)

【現時点の制約と今後の課題】
- HttpOnly Cookie への移行には、独自ドメインでフロントと API を同一サイトにする、またはリバースプロキシで同一オリジンにする、といった構成の変更が前提になる
- CSP（Content Security Policy）は未導入
- リロード時にサーバーへ認証状態を確認する処理（validate_token）は未実装。<br>
期限切れなどは、API が 401 を返した時点で検知してログイン画面へ戻している

## 開発環境について

以前は Vagrant + VirtualBoxで開発していましたが、Dockerへ移行しました。

### 移行理由：

- **起動速度**：VMはOS全体を仮想化するため起動が遅いが、Dockerはホストのカーネルを共有するため数秒〜数十秒で起動する
- **リソース効率**：VM専用のメモリ・ディスク確保が不要になり、より軽量
- **構成のコード化**：Dockerfile / docker-compose.yml により、環境構成がバージョン管理・共有可能になる
- **実務での採用率**：コンテナ技術の実務での採用率を踏まえ、実践的なスキルとして習得

### 移行の過程で直面した技術的な課題(一例)：
- Debian bullseyeのEOLに伴うapt-getのリポジトリエラーへの対応
- Node.jsコンテナにおける volumes マウントと node_modules / dist の競合問題への対応
- SPA(フロントエンド)とAPI(バックエンド)間のCORS設定、コンテナ間通信における名前解決の違いへの対応

Qiita 技術記事：[CentOS 7 の VM 環境から Docker へ移行：Rails 6 + MySQL 8.0 のバックエンドを Docker 化する（レガシー環境）](https://qiita.com/matsuura_eng/items/c05ad531294caad360fc)

## ローカルでの開発環境構築(開発者向け)

> 動作の確認だけであれば、上記の本番環境URLをご覧いただくのが簡単です。

### 前提

- Docker Desktop がインストールされていること

### セットアップ手順

1. リポジトリをclone

   git clone <リポジトリURL>

2. `rails-app/artstyle-navigator-back/.env` を作成し、以下を設定

```ruby
   DATABASE_DEV_USER=
   DATABASE_DEV_PASSWORD=
   DATABASE_DEV_HOST=db
   DATABASE_DEV_NAME=
   MYSQL_ROOT_PASSWORD=
   RAILS_ENV=development
```
3. `rails-app/artstyle-navigator-back/config/master.key` を配置

   このファイルは `.gitignore` により意図的にリポジトリに含まれていません。<br>
   動作確認には別途鍵の共有が必要です。

4. リポジトリ直下に `.env` を作成し、以下を設定

  ```ruby
   DATABASE_DEV_USER=
   DATABASE_DEV_PASSWORD=
   DATABASE_DEV_HOST=db
   DATABASE_DEV_NAME=
   MYSQL_ROOT_PASSWORD=
  ```

5. コンテナを起動

   `docker compose up`

6. (初回のみ)別ターミナルでマイグレーションとシード投入
```bash
   docker compose exec backend bin/rails db:migrate RAILS_ENV=development
   docker compose exec backend bin/rails db:seed RAILS_ENV=development
```
7. ブラウザでアクセス

   http://localhost:8000


## ■機能一覧
○ログイン機能
- 新規ユーザー登録/退会(ユーザー名、メールアドレス、パスワード、パスワード確認)
- ログイン(メールアドレス、パスワード)
- ログアウト

○マイページ機能
- アカウント情報変更/アカウント削除
- フォローしているユーザー一覧表示機能
- フォロワー一覧表示機能
- 自分が投稿した絵の一覧表示

○フォロー/アンフォロー機能
- ユーザーをフォロー/アンフォローする機能

○投稿機能
- 絵とテキストの投稿機能

○検索機能
- さまざまな絵柄の投稿を検索する機能

○絵柄診断機能
- 自分の絵柄を診断する機能

○ゲストログイン
- ゲストログイン機能


## ■ ER図
<img width="1000" height="437" alt="絵柄ER図PF drawio" src="https://github.com/user-attachments/assets/0ee9edc4-ebaf-452e-8f3b-753927a2f99e" />


## ■ 使用技術一覧

◇フロントエンド
- HTML/CSS
- JavaScript
- Nuxt.js(2.17.2)(SPAモード)
- Vuetify (UIフレームワーク)
- ESLint/Prettier(コード解析ツール)

◇バックエンド
- Ruby(3.3.14)
- Ruby on Rails(6.1.7)
- MySQL(8.0.31)
- Rubocop (コード解析ツール)
- Rspec (テスト)

◇バージョン管理
- Git/GitHub

◇開発環境
- Visual Studio Code
- Docker
