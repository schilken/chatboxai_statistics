# ChatboxAI Statistics Tool

A CLI tool to extract statistics from ChatboxAI data files.

## Features

- Reads ChatboxAI config.json file
- Analyzes sessions starting with "session:" prefix
- Calculates statistics per AI model:
  - Number of sessions
  - Number of requests
  - Total tokens used
  - Latency statistics (min, max, average)

## Installation

1. Make sure you have Dart SDK installed
2. Clone this repository
3. Run `dart pub get` to install dependencies

## Usage

### Using default config file location
```bash
dart run bin/chatboxai_stats.dart
```

### Using custom config file
```bash
dart run bin/chatboxai_stats.dart --file /path/to/config.json
```

### Help
```bash
dart run bin/chatboxai_stats.dart --help
```

## Default Config File Location

The tool looks for the config file at:
`$HOME/Library/Application Support/xyz.chatboxapp.app/config.json`

## Example Output

```
model                                             |sessions | requests | usedTokens |         latency 
                                                  |         |          |            |     min | max   |  avr  
Groq API (openai/gpt-oss-120b)                    |       3 |       10 |      23223 |    1250 | 12000 |  3000
Chatbox AI (Chatbox AI 3.5).                      |       5 |       34 |       2333 |    3250 |  7000 |  2200
LM Studio (gpt-oss-20b)                           |       4 |       50 |      52333 |    2250 |  9000 |  5400 
OpenRouter (deepseek/deepseek-chat-v3-0324:free)  |       3 |       10 |      23223 |    6250 | 13000 | 12000
```

## Build a macos binary

dart compile exe bin/chatboxai_stats.dart

better rename the created 
mv chatboxai_stats.exe chatboxai_stats 