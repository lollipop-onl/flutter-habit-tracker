# Habit Tracker App

Flutter製の習慣トラッカーアプリ。Androidホーム画面ウィジェットに対応。

## Tech Stack

- Flutter (Dart) - SDK >= 3.0.0
- `home_widget: ^0.6.0` - ホーム画面ウィジェット連携
- `shared_preferences: ^2.3.0` - ローカルデータ永続化
- `uuid: ^4.0.0` - 習慣ID生成

## App Overview

### 機能要件
- 習慣の追加（名前 + 絵文字アイコン）
- 習慣の削除（スワイプ or 長押し）
- 毎日チェックON/OFF
- 日付をまたいだら自動リセット（チェック状態のみ、習慣リストは保持）
- 直近7日分の達成履歴を保存

### ホーム画面ウィジェット
- 今日の習慣リスト（最大5件）と各チェック状態（✅ / ⬜）
- 全体達成率のプログレスバー（例：3/5 = 60%）
- ウィジェットタップでアプリ起動

## Widget Data Contract

`HabitService` が `HomeWidget.saveWidgetData()` で以下のキーを書き込む。
Androidネイティブ側はこれを読み取って RemoteViews を更新する。

| キー | 型 | 内容 |
|---|---|---|
| `hw_habits_json` | String (JSON) | `[{"name":"運動","emoji":"🏃","done":true}, ...]` 最大5件 |
| `hw_completion_rate` | double | 0.0〜1.0 |
| `hw_today_label` | String | `"3 / 5 完了"` |

ウィジェット更新は必ず以下を呼ぶ:
```dart
await HomeWidget.updateWidget(androidName: 'HabitWidgetProvider');
```

## Directory Structure

```
lib/
├── main.dart
├── models/
│   └── habit.dart                # Habitモデル + JSON変換
├── services/
│   └── habit_service.dart        # CRUD + 日付リセット + ウィジェット更新
├── screens/
│   └── home_screen.dart          # メイン画面
└── widgets/
    ├── habit_tile.dart           # 習慣1行コンポーネント
    └── add_habit_dialog.dart     # 追加ダイアログ

android/app/src/main/
├── kotlin/com/example/habit_tracker/
│   ├── MainActivity.kt
│   └── HabitWidgetProvider.kt    # AppWidgetProvider実装
├── res/
│   ├── layout/
│   │   └── habit_widget.xml      # ウィジェットレイアウト
│   └── xml/
│       └── habit_widget_info.xml # ウィジェットメタ情報
└── AndroidManifest.xml
```

## Coding Guidelines

- Dart のクラスはすべて `freezed` を使わず、シンプルな手書きクラスで実装する
- 状態管理は `StatefulWidget` + `setState` で十分（Riverpod等は使わない）
- エラーハンドリングは try/catch で包み、失敗時は `debugPrint` のみ
- ウィジェット更新は習慣の追加・削除・チェック変更のたびに必ず呼ぶ
