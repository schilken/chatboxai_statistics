#!/usr/bin/env dart

import 'dart:convert';
import 'dart:io';
import 'package:args/args.dart';
import 'package:path/path.dart' as path;

class SessionStats {
  String model;
  int sessionCount = 0;
  int requestCount = 0;
  int totalTokensUsed = 0;
  List<int> latencies = [];

  SessionStats(this.model);

  void addLatency(int latency) {
    latencies.add(latency);
  }

  int get minLatency => latencies.isEmpty ? 0 : latencies.reduce((a, b) => a < b ? a : b);
  int get maxLatency => latencies.isEmpty ? 0 : latencies.reduce((a, b) => a > b ? a : b);
  double get avgLatency => latencies.isEmpty ? 0 : latencies.reduce((a, b) => a + b) / latencies.length;
}

class ChatboxStatsAnalyzer {
  Map<String, SessionStats> modelStats = {};

  void analyzeConfigFile(String filePath) {
    try {
      final file = File(filePath);
      if (!file.existsSync()) {
        print('Error: Config file not found at $filePath');
        exit(1);
      }

      final content = file.readAsStringSync();
      final Map<String, dynamic> config = jsonDecode(content);

      // Process only keys starting with "session:"
      for (final entry in config.entries) {
        if (entry.key.startsWith('session:')) {
          _processSession(entry.value as Map<String, dynamic>);
        }
      }
    } catch (e) {
      print('Error reading or parsing config file: $e');
      exit(1);
    }
  }

  void _processSession(Map<String, dynamic> session) {
    final messages = session['messages'] as List<dynamic>?;
    if (messages == null) return;

    String? currentModel;
    
    // Count this session for the model
    for (final message in messages) {
      final msg = message as Map<String, dynamic>;
      final model = msg['model'] as String?;
      
      if (model != null) {
        currentModel = model;
        
        // Initialize model stats if not exists
        if (!modelStats.containsKey(model)) {
          modelStats[model] = SessionStats(model);
        }
      }
      
      // Process assistant messages with statistics
      if (msg['role'] == 'assistant' && currentModel != null) {
        final stats = modelStats[currentModel]!;
        
        // Count request
        stats.requestCount++;
        
        // Add tokens used
        final tokensUsed = msg['tokensUsed'] as int?;
        if (tokensUsed != null) {
          stats.totalTokensUsed += tokensUsed;
        }
        
        // Add latency
        final firstTokenLatency = msg['firstTokenLatency'] as int?;
        if (firstTokenLatency != null) {
          stats.addLatency(firstTokenLatency);
        }
      }
    }
    
    // Increment session count for the model used in this session
    if (currentModel != null) {
      modelStats[currentModel]!.sessionCount++;
    }
  }

  void printStatistics() {
    if (modelStats.isEmpty) {
      print('No session data found.');
      return;
    }

    // Print header
    print('model                                             |sessions | requests | usedTokens |         latency ');
    print('                                                  |         |          |            |    min | max   |  avr  ');

    // Sort models by name for consistent output
    final sortedModels = modelStats.keys.toList()..sort();

    for (final modelName in sortedModels) {
      final stats = modelStats[modelName]!;
      
      // Format model name with padding
      final modelPadded = modelName.padRight(49);
      
      // Format numbers with right alignment
      final sessions = stats.sessionCount.toString().padLeft(8);
      final requests = stats.requestCount.toString().padLeft(9);
      final tokens = stats.totalTokensUsed.toString().padLeft(11);
      final minLat = stats.minLatency.toString().padLeft(7);
      final maxLat = stats.maxLatency.toString().padLeft(6);
      final avgLat = stats.avgLatency.round().toString().padLeft(5);
      
      print('$modelPadded |$sessions |$requests |$tokens |$minLat |$maxLat |$avgLat');
    }
  }
}

void main(List<String> arguments) {
  final parser = ArgParser()
    ..addFlag('help', abbr: 'h', help: 'Show this help message')
    ..addOption('file', abbr: 'f', help: 'Path to the config.json file');

  try {
    final results = parser.parse(arguments);

    if (results['help'] as bool) {
      print('ChatboxAI Statistics Tool');
      print('');
      print('Usage: chatboxai_stats [options]');
      print('');
      print(parser.usage);
      return;
    }

    String configPath;
    if (results['file'] != null) {
      configPath = results['file'] as String;
    } else {
      // Default path: $HOME/Library/Application Support/xyz.chatboxapp.app/config.json
      final homeDir = Platform.environment['HOME'];
      if (homeDir == null) {
        print('Error: HOME environment variable not found');
        exit(1);
      }
      configPath = path.join(homeDir, 'Library', 'Application Support', 'xyz.chatboxapp.app', 'config.json');
    }

    final analyzer = ChatboxStatsAnalyzer();
    analyzer.analyzeConfigFile(configPath);
    analyzer.printStatistics();

  } catch (e) {
    print('Error: $e');
    print('');
    print('Use --help for usage information');
    exit(1);
  }
}
