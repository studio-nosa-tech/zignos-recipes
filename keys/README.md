# 署名鍵

このディレクトリには **公開鍵だけ** を置きます。秘密鍵は絶対にコミットしません。

| ファイル | 内容 |
|---|---|
| `recipes-signing.pub` | レシピツリー署名用の公式 Ed25519 公開鍵 |
| `retired/<keyid>.pub` | ローテーション前の公開鍵(履歴検証用) |

`recipes-signing.pub` がまだ無い間は、CI の署名検証はスキップされます。
公式鍵を生成したら、このファイルを追加して `scripts/sign-recipes.sh` で
ツリーに署名してください。

## 鍵の生成(オフライン USB)

秘密鍵は **オフラインの USB メモリ**(できれば LUKS 暗号化 + ext4)で生成し、
ビルドホストや Git リポジトリから切り離して保管します。
`zpkg` の秘密鍵はパスフレーズ無しの PKCS#8 PEM なので、USB 自体の暗号化が前提です。
`zpkg` は秘密鍵が 0600 以外だと読み込みを拒否するため、FAT32 / exFAT ではなく
Unix のパーミッションを保持できるファイルシステムを使ってください。

> **WSL の `/mnt/d` では署名しないでください。** DrvFs は全ファイルを 0777 として
> 見せるため、manifest の mode が壊れて CI の検証に失敗します。Linux の ext4
> (ビルド VM や WSL 内のコピー)で署名するか、`scripts/sign-recipes.sh` の
> mode チェックで検出された場合はツリーを ext4 にコピーして再署名してください。

信頼できる `zpkg` を用意した Linux 上で:

```sh
umask 077
mkdir -p /media/zignos-signing
zpkg key generate \
  --private /media/zignos-signing/zignos-recipes.key \
  --public  /media/zignos-signing/zignos-recipes.pub
```

表示された `keyid`(64 hex)が **fingerprint** です。`recipes-signing.pub` を
このリポジトリの `keys/` にコピーし、`keyid` を公式サイトとリリースノートに
掲載します。

- 秘密鍵は 2 本目のオフライン媒体にバックアップする
- `zignos-recipes.key` をリポジトリ、ビルドホストの通常領域、クラウドに置かない
- 鍵を失うと次のコミットから署名できなくなる。バックアップを確認してから運用を始める

## コミットごとの署名

`main` へ push する各コミットは、次の流れで署名します。

```sh
# 1. 変更を作り、いったん全部 stage する(未追跡ファイルを残さない)
git add -A

# 2. USB をマウントして署名(manifest と .sig が更新・stage される)
ZIGNOS_SIGNING_KEY=/media/zignos-signing/zignos-recipes.key \
  scripts/sign-recipes.sh

# 3. コミットして push 前に検証
git commit -m "..."
scripts/verify-recipes.sh

git push origin main
```

- `recipes.manifest` は全チャンネルの全ファイルの sha256 / size / mode を列挙します
- `recipes.manifest.sig` は manifest の実バイト列への署名です
- `generation` は前回の manifest から自動で +1 されます
- 有効期限は既定 180 日です。変更が無くても期限前に再署名コミットが必要です
- CI は `main` への push で `scripts/verify-recipes.sh` と同じ検証を行います

初回は次の 1 回だけ、push 前の自動検証を有効にします。

```sh
git config core.hooksPath .githooks
```

`main` への push 時に `.githooks/pre-push` が `scripts/verify-recipes.sh` を
実行し、署名が無い・古い・改ざんされている場合は push を中止します。

## コントリビューターの PR

外部からの PR は署名できません。レビュー後にメンテナがマージし、
その後のコミットで署名を付ける運用です。PR の CI では署名検証を要求しません。

## 鍵のローテーション

1. 新しい鍵をオフライン USB で生成する
2. 新しい公開鍵を `keys/recipes-signing.pub` に置き、古い鍵を `keys/retired/<keyid>.pub` に移す
3. 新しい鍵で `scripts/sign-recipes.sh` を実行する
4. fingerprint をサイトとリリースノートで告知する
5. 古い鍵は履歴検証用に `retired/` へ残す

`zpkg` は `trusted.d` に複数の公開鍵を置けるため、移行期間中は新旧両方を
信頼できます。
