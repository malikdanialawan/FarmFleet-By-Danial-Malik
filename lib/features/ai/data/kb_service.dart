import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

class KbChunk {
  const KbChunk({
    required this.id,
    required this.title,
    required this.tags,
    required this.text,
  });

  factory KbChunk.fromJson(Map<String, dynamic> json) {
    final rawTags = json['tags'];
    return KbChunk(
      id: (json['id'] as String? ?? '').trim(),
      title: (json['title'] as String? ?? '').trim(),
      tags: rawTags is List
          ? rawTags.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList(growable: false)
          : const <String>[],
      text: (json['text'] as String? ?? '').trim(),
    );
  }

  final String id;
  final String title;
  final List<String> tags;
  final String text;
}

class KbMatch {
  const KbMatch({required this.chunk, required this.score});

  final KbChunk chunk;
  final double score;
}

final kbServiceProvider = Provider<KbService>((ref) => KbService());

class KbService {
  static const String _assetPath = 'assets/knowledge/farmfleet_kb.json';

  static final RegExp _tokenRegex = RegExp(r'[\p{L}\p{N}]+', unicode: true);

  static const Set<String> _stopWords = <String>{
    'a', 'an', 'and', 'are', 'as', 'at', 'be', 'by', 'can', 'do', 'for',
    'from', 'how', 'i', 'in', 'is', 'it', 'me', 'my', 'of', 'on', 'or',
    'the', 'to', 'what', 'when', 'where', 'which', 'who', 'why', 'with',
    'you', 'your', 'ka', 'ke', 'ki', 'ko', 'kya', 'hai', 'hain', 'mein',
    'se', 'aur', 'par', 'ye', 'wo', 'کو', 'کا', 'کے', 'کی', 'میں', 'سے',
    'اور', 'پر', 'ہے', 'ہیں', 'کیا',
  };

  List<KbChunk>? _chunks;
  List<Map<String, int>> _docTermFreqs = const <Map<String, int>>[];
  List<Set<String>> _titleTokens = const <Set<String>>[];
  List<Set<String>> _tagTokens = const <Set<String>>[];
  Map<String, double> _idf = const <String, double>{};

  Future<void> ensureLoaded() async {
    if (_chunks != null) return;
    final raw = await rootBundle.loadString(_assetPath);
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      _chunks = const <KbChunk>[];
      return;
    }

    final chunks = decoded
        .whereType<Map<String, dynamic>>()
        .map(KbChunk.fromJson)
        .where((c) => c.id.isNotEmpty && c.text.isNotEmpty)
        .toList(growable: false);

    final docFreq = <String, int>{};
    final tfs = <Map<String, int>>[];
    final titleSets = <Set<String>>[];
    final tagSets = <Set<String>>[];

    for (final chunk in chunks) {
      final tTokens = tokenize(chunk.title).toSet();
      final gTokens = tokenize(chunk.tags.join(' ')).toSet();
      final bodyTokens = tokenize('${chunk.title} ${chunk.tags.join(' ')} ${chunk.text}');

      final tf = <String, int>{};
      for (final tok in bodyTokens) {
        tf[tok] = (tf[tok] ?? 0) + 1;
      }
      for (final tok in tf.keys) {
        docFreq[tok] = (docFreq[tok] ?? 0) + 1;
      }

      tfs.add(tf);
      titleSets.add(tTokens);
      tagSets.add(gTokens);
    }

    final n = chunks.length;
    final idf = <String, double>{};
    docFreq.forEach((term, df) {
      idf[term] = math.log((n + 1) / (df + 1)) + 1.0;
    });

    _chunks = chunks;
    _docTermFreqs = tfs;
    _titleTokens = titleSets;
    _tagTokens = tagSets;
    _idf = idf;
  }

  static const Map<String, List<String>> _synonyms = <String, List<String>>{
    'fee': <String>['commission', 'plan', 'rate'],
    'charge': <String>['commission', 'rate', 'price'],
    'cut': <String>['commission'],
    'percentage': <String>['commission'],
    'commission': <String>['fee', 'plan'],
    'subscription': <String>['plan', 'plus', 'pro'],
    'package': <String>['plan'],
    'tier': <String>['plan'],
    'upgrade': <String>['plan', 'plus', 'pro'],
    'security': <String>['deposit'],
    'caution': <String>['deposit'],
    'advance': <String>['deposit', 'payment'],
    'deposit': <String>['security', 'payment'],
    'problem': <String>['dispute', 'report'],
    'issue': <String>['dispute', 'report'],
    'complaint': <String>['dispute', 'report'],
    'conflict': <String>['dispute'],
    'breakdown': <String>['dispute', 'damage'],
    'damage': <String>['dispute'],
    'crop': <String>['season', 'wheat', 'rice', 'cotton', 'sugarcane'],
    'harvest': <String>['season', 'harvester', 'thresher'],
    'sowing': <String>['season', 'tractor', 'seed'],
    'season': <String>['crop', 'harvest', 'sowing'],
    'tractor': <String>['machine', 'equipment'],
    'harvester': <String>['machine', 'equipment'],
    'thresher': <String>['machine', 'equipment'],
    'rotavator': <String>['machine', 'equipment'],
    'sprayer': <String>['machine', 'equipment'],
    'trolley': <String>['machine', 'equipment'],
    'equipment': <String>['machine'],
    'machine': <String>['equipment', 'tractor'],
    'jazzcash': <String>['payment'],
    'easypaisa': <String>['payment'],
    'bank': <String>['payment'],
    'cash': <String>['payment'],
    'pay': <String>['payment'],
    'rent': <String>['booking', 'rate'],
    'rental': <String>['booking', 'rate'],
    'book': <String>['booking'],
    'price': <String>['rate', 'cost'],
    'cost': <String>['rate', 'price'],
    'rate': <String>['price', 'cost'],
    'cancel': <String>['cancellation', 'booking'],
    'cancellation': <String>['cancel', 'booking'],
  };

  List<String> tokenize(String input) {
    final matches = _tokenRegex.allMatches(input.toLowerCase());
    final tokens = <String>[];
    for (final m in matches) {
      final raw = m.group(0);
      if (raw == null || raw.length < 2) continue;
      if (_stopWords.contains(raw)) continue;
      final token = _stemToken(raw);
      if (token.length < 2 || _stopWords.contains(token)) continue;
      tokens.add(token);
    }
    return tokens;
  }

  String _stemToken(String token) {
    if (token.length > 4 && token.endsWith('ies')) {
      return '${token.substring(0, token.length - 3)}y';
    }
    if (token.length > 4 &&
        (token.endsWith('ches') ||
            token.endsWith('shes') ||
            token.endsWith('xes') ||
            token.endsWith('sses') ||
            token.endsWith('zes'))) {
      return token.substring(0, token.length - 2);
    }
    if (token.length > 3 &&
        token.endsWith('s') &&
        !token.endsWith('ss') &&
        !token.endsWith('us') &&
        !token.endsWith('is')) {
      return token.substring(0, token.length - 1);
    }
    if (token.length > 5 && token.endsWith('ing')) {
      return token.substring(0, token.length - 3);
    }
    if (token.length > 4 && token.endsWith('ed')) {
      return token.substring(0, token.length - 2);
    }
    return token;
  }

  Future<List<KbMatch>> retrieve(String query, {int topK = 3}) async {
    await ensureLoaded();
    final chunks = _chunks;
    if (chunks == null || chunks.isEmpty) return const <KbMatch>[];

    final qTokens = tokenize(query);
    if (qTokens.isEmpty) return const <KbMatch>[];

    final weightedQueryTerms = <String, double>{};
    for (final q in qTokens) {
      weightedQueryTerms[q] = 1.0;
      final syns = _synonyms[q];
      if (syns != null) {
        for (final s in syns) {
          weightedQueryTerms.putIfAbsent(s, () => 0.75);
        }
      }
    }

    final lowerQuery = query.toLowerCase();
    final scored = <KbMatch>[];

    for (var i = 0; i < chunks.length; i++) {
      final chunk = chunks[i];
      final tf = _docTermFreqs[i];
      final titleSet = _titleTokens[i];
      final tagSet = _tagTokens[i];

      var score = 0.0;
      weightedQueryTerms.forEach((q, weight) {
        final termCount = tf[q] ?? 0;
        final idf = _idf[q] ?? 1.0;
        if (termCount > 0) {
          score += weight * (1 + math.log(termCount)) * idf;
        }
        if (titleSet.contains(q)) {
          score += weight * 2.2 * idf;
        }
        if (tagSet.contains(q)) {
          score += weight * 2.8 * idf;
        }
      });

      // Bonus for exact multi-word tag phrase match.
      for (final tag in chunk.tags) {
        final t = tag.toLowerCase();
        if (t.contains(' ') && lowerQuery.contains(t)) {
          score += 4.0;
        }
      }

      if (score > 0) {
        scored.add(KbMatch(chunk: chunk, score: score));
      }
    }

    scored.sort((a, b) => b.score.compareTo(a.score));
    return scored.take(topK).toList(growable: false);
  }
}
