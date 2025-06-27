# ブランチ保護ルールの設定

このドキュメントでは、プルリクエストでRuboCopとRSpecの両方が成功した場合のみマージできるようにするためのブランチ保護ルールの設定方法を説明します。

## 設定手順

### 1. GitHubリポジトリの設定ページにアクセス

1. GitHubでリポジトリを開く
2. `Settings` タブをクリック
3. 左サイドバーから `Branches` をクリック

### 2. ブランチ保護ルールを追加

1. `Add rule` ボタンをクリック
2. `Branch name pattern` に `develop` と `master` を設定
3. 以下の設定を有効にする：

#### 必須のステータスチェック
- `Require status checks to pass before merging` をチェック
- `Require branches to be up to date before merging` をチェック
- 以下のステータスチェックを追加：
  - `rubocop` (RuboCopジョブ)
  - `test` (RSpecテストジョブ)

#### 直接プッシュの制限
- `Restrict pushes that create files` をチェック
- `Restrict pushes that create files that are larger than 100 MB` をチェック
- `Restrict pushes that create files that are larger than 100 MB` の下にある `Restrict pushes to matching branches` をチェック

#### その他の推奨設定
- `Require pull request reviews before merging` をチェック
- `Require review from code owners` をチェック（コードオーナーが設定されている場合）
- `Dismiss stale PR approvals when new commits are pushed` をチェック
- `Allow force pushes` は**チェックしない**（デフォルト）
- `Allow deletions` は**チェックしない**（デフォルト）

### 3. 設定を保存

1. `Create` ボタンをクリックして設定を保存

## 動作確認

設定後、以下の手順で動作を確認できます：

### プルリクエストの動作確認
1. 新しいブランチを作成
2. コードを変更してプルリクエストを作成
3. CIワークフローが実行されることを確認
4. RuboCopとRSpecの両方が成功するまでマージボタンが無効化されることを確認

### 直接プッシュの制限確認
1. developブランチに直接pushしようとする
2. 以下のようなエラーが表示されることを確認：
   ```
   remote: error: GH006: Protected branch update failed for refs/heads/develop.
   remote: error: Required status check "rubocop" is expected.
   remote: error: Required status check "test" is expected.
   To https://github.com/username/repository.git
    ! [remote rejected] develop -> develop (protected branch hook declined)
   error: failed to push some refs to 'https://github.com/username/repository.git'
   ```

## 注意事項

- ブランチ保護ルールは、設定したブランチ（`develop`、`master`）にのみ適用されます
- 管理者権限を持つユーザーのみがブランチ保護ルールをバイパスできます
- プルリクエストのマージは、すべての必須ステータスチェックが成功するまでブロックされます
- 直接プッシュは完全にブロックされ、プルリクエスト経由でのみ変更が可能になります

## 推奨ワークフロー

1. 新しい機能ブランチを作成
   ```bash
   git checkout -b feature/new-feature
   ```

2. 変更をコミット
   ```bash
   git add .
   git commit -m "Add new feature"
   ```

3. プルリクエストを作成
   ```bash
   git push origin feature/new-feature
   ```

4. GitHubでプルリクエストを作成し、レビューを依頼

5. CIチェックが成功し、レビューが承認されたらマージ

6. ブランチを削除
   ```bash
   git branch -d feature/new-feature
   git push origin --delete feature/new-feature
   ``` 