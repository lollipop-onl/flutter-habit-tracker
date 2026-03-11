# 実装 Plan: Habit Tracker App

このファイルを Claude Code に渡して、Step 1 から順番に実行させる。
各 Step は独立したプロンプトとして使う。

---

## 前提: プロジェクト作成（手動）

Claude Code を起動する前に以下を手動で実行しておく:

```bash
flutter create habit_tracker --org com.example
cd habit_tracker
```

その後、このディレクトリ内に `CLAUDE.md` を配置してから Claude Code を起動する。

---

## Step 1: pubspec.yaml と Habitモデル

```
CLAUDE.md の仕様に従って、以下を実装してください。

1. pubspec.yaml に依存パッケージを追加
   - home_widget: ^0.6.0
   - shared_preferences: ^2.3.0
   - uuid: ^4.0.0

2. lib/models/habit.dart を作成
   - id: String (UUID)
   - name: String
   - emoji: String
   - isDone: bool
   - createdAt: DateTime
   - toJson() / fromJson() を実装

完了したら `flutter pub get` を実行して依存解決を確認してください。
```

---

## Step 2: HabitService

```
CLAUDE.md の仕様に従って lib/services/habit_service.dart を実装してください。

要件:
- SharedPreferences を使って習慣リストを永続化
- loadHabits(): 保存データを読み込む。保存日付が今日でなければ isDone をすべて false にリセット
- saveHabits(): リストを保存し、保存日付（yyyy-MM-dd）も一緒に記録
- addHabit(name, emoji): UUID でIDを生成して追加
- deleteHabit(id): IDで削除
- toggleHabit(id): isDone を反転
- updateWidget(): CLAUDE.md の Data Contract に従い HomeWidget.saveWidgetData() で3つのキーを書き込み、HomeWidget.updateWidget() を呼ぶ

addHabit / deleteHabit / toggleHabit はそれぞれ saveHabits() と updateWidget() を呼ぶこと。
```

---

## Step 3: Flutter UI

```
CLAUDE.md の仕様に従って以下のUIファイルを実装してください。

1. lib/widgets/add_habit_dialog.dart
   - AlertDialog で習慣名（TextField）と絵文字（6択ボタン: 🏃💪📚🧘🍎💤）を選択
   - 「追加」ボタンで name と emoji を返す

2. lib/widgets/habit_tile.dart
   - ListTile ベース
   - 左に絵文字、中央に習慣名、右にチェックボックス
   - スワイプで削除（Dismissible）

3. lib/screens/home_screen.dart
   - StatefulWidget
   - initState で HabitService.loadHabits() を呼ぶ
   - FloatingActionButton で AddHabitDialog を開く
   - ListView で HabitTile を並べる
   - 上部に今日の達成率（プログレスバー + テキスト）を表示

4. lib/main.dart
   - HomeScreen を起動するだけのシンプルな実装
   - アプリ名: "Habit Tracker"
   - テーマ: Material3、seed color は green

実装後 `flutter run` で起動確認してください。
```

---

## Step 4: Android ウィジェット

```
CLAUDE.md の仕様に従って Android ホーム画面ウィジェットを実装してください。

1. android/app/src/main/res/xml/habit_widget_info.xml
   - minWidth: 250dp, minHeight: 110dp
   - updatePeriodMillis: 1800000 (30分)
   - initialLayout: @layout/habit_widget

2. android/app/src/main/res/layout/habit_widget.xml
   - 縦並び LinearLayout
   - 上部: "今日の習慣" ラベル（白文字）
   - 中部: hw_habits_json を表示する TextView 5行分（id: habit_1〜habit_5）
   - 下部: ProgressBar（水平）+ hw_today_label の TextView
   - 背景: 角丸（radius 16dp）、半透明ダーク（#CC1C1C1C）

3. android/app/src/main/kotlin/com/example/habit_tracker/HabitWidgetProvider.kt
   - AppWidgetProvider を継承
   - onUpdate で HomeWidget.getWidgetData() を使い hw_habits_json と hw_today_label を取得
   - hw_habits_json をパースして habit_1〜habit_5 の TextView を更新（足りない行は GONE）
   - hw_completion_rate でProgressBar の progress を更新（max=100）
   - ウィジェットタップで MainActivity を開く PendingIntent をセット

4. android/app/src/main/AndroidManifest.xml に以下を追加
   - HabitWidgetProvider の <receiver> タグ
   - APPWIDGET_UPDATE intent-filter
   - android:resource="@xml/habit_widget_info" の <meta-data>

実装後 `flutter build apk --debug` でビルドエラーがないか確認してください。
```

---

## Step 5: 実機インストールと動作確認

```
以下のコマンドでビルドと実機インストールを行ってください。

1. flutter build apk --release
2. adb install -r build/app/outputs/flutter-apk/app-release.apk

インストール後、ホーム画面でウィジェットを追加する手順をテキストで案内してください。
（ウィジェットの追加方法: ホーム画面長押し → ウィジェット → Habit Tracker）

もしビルドエラーが出た場合は修正してください。
```

---

## トラブルシュート用プロンプト（必要に応じて使う）

### ウィジェットが更新されない
```
ウィジェットの表示が更新されません。
HabitService.updateWidget() が正しく呼ばれているか確認し、
HomeWidget.updateWidget() に渡す androidName が
AndroidManifest.xml の receiver の android:name と一致しているか確認して修正してください。
```

### ビルドエラー: Kotlin コンパイルエラー
```
以下のビルドエラーを修正してください:
[エラーログをここに貼る]
```

### 日付リセットが動かない
```
アプリを翌日起動してもチェック状態がリセットされません。
HabitService.loadHabits() の日付比較ロジックを確認し、
SharedPreferences に保存している日付キーと比較フォーマットが
一致しているか確認して修正してください。
```
