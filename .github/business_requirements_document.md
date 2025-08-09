# BRD CLI Tool to extract statistics from chatbox data file

- create a minimalistic CLI tool in Dart
- the tool reads the data file "$HOME/Library/Application Support/xyz.chatboxapp.app/config.json"
- it parses the json and ignores everything except keys starting with "session:"
- for each model it counts the sessions, the requests, the usedTokens and calculates the average, min and max firstTokenLatency of the requests
- see the chatbox_sample.json

Example output as table in markdown:
"""
model                                             |sessions | requests | usedTokens |         latency 
                                                  |         |          |            |     min | max   |  avr  
Groq API (openai/gpt-oss-120b)                    |       3 |       10 |      23223 |    1250 | 12000 |  3000
Chatbox AI (Chatbox AI 3.5).                      |       5 |       34 |       2333 |    3250 |  7000 |  2200
LM Studio (gpt-oss-20b)                           |       4 |       50 |      52333 |    2250 |  9000 |  5400 
OpenRouter (deepseek/deepseek-chat-v3-0324:free)  |       3 |       10 |      23223 |    6250 | 13000 | 12000
"""
