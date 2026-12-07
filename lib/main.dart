import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CloudGamingApp());
}

class CloudGame {
  final int id;
  final String title;
  final String genre;
  final String platform;
  final String gameUrl;
  final String thumbnail;
  final String shortDescription;
  final int popularityRank;

  const CloudGame({
    required this.id,
    required this.title,
    required this.genre,
    required this.platform,
    required this.gameUrl,
    required this.thumbnail,
    required this.shortDescription,
    required this.popularityRank,
  });

  factory CloudGame.fromFreeToGameJson(Map<String, dynamic> json, int index) {
    return CloudGame(
      id: json['id'] as int? ?? index + 1,
      title: (json['title'] as String? ?? 'لعبة سحابية').trim(),
      genre: (json['genre'] as String? ?? 'أكشن').trim(),
      platform: (json['platform'] as String? ?? 'Web Browser').trim(),
      gameUrl: (json['game_url'] as String? ?? 'https://www.freetogame.com').trim(),
      thumbnail: (json['thumbnail'] as String? ?? '').trim(),
      shortDescription: (json['short_description'] as String? ?? '').trim(),
      popularityRank: index + 1,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'genre': genre,
        'platform': platform,
        'game_url': gameUrl,
        'thumbnail': thumbnail,
        'short_description': shortDescription,
        'rank': popularityRank,
      };

  factory CloudGame.fromSavedJson(Map<String, dynamic> json) {
    return CloudGame(
      id: json['id'] as int? ?? 1,
      title: json['title'] as String? ?? '',
      genre: json['genre'] as String? ?? '',
      platform: json['platform'] as String? ?? '',
      gameUrl: json['game_url'] as String? ?? '',
      thumbnail: json['thumbnail'] as String? ?? '',
      shortDescription: json['short_description'] as String? ?? '',
      popularityRank: json['rank'] as int? ?? 1,
    );
  }
}

class PlayHistoryEntry {
  final String gameTitle;
  final String playedAt;
  final int minutesSpent;

  const PlayHistoryEntry({
    required this.gameTitle,
    required this.playedAt,
    required this.minutesSpent,
  });

  Map<String, dynamic> toJson() => {
        'gameTitle': gameTitle,
        'playedAt': playedAt,
        'minutesSpent': minutesSpent,
      };

  factory PlayHistoryEntry.fromJson(Map<String, dynamic> json) {
    return PlayHistoryEntry(
      gameTitle: json['gameTitle'] as String? ?? '',
      playedAt: json['playedAt'] as String? ?? '',
      minutesSpent: json['minutesSpent'] as int? ?? 1,
    );
  }
}

class CloudGamesRepository {
  static const String _cacheKey = 'cloud_games_catalog_v1';
  static const String _apiUrl =
      'https://www.freetogame.com/api/games?platform=browser&sort-by=popularity';

  static const List<CloudGame> _builtinCatalog = [
    CloudGame(
      id: 9001,
      title: 'Krunker.io (لعب سحابي مباشر)',
      genre: 'تصويب سريع',
      platform: 'سحابي - متصفح',
      gameUrl: 'https://krunker.io/',
      thumbnail: '',
      shortDescription: 'لعبة تصويب ثلاثية الأبعاد سريعة تعمل مباشرة عبر السحابة.',
      popularityRank: 1,
    ),
    CloudGame(
      id: 9002,
      title: 'Slither.io (لعب سحابي مباشر)',
      genre: 'أركيد جماعي',
      platform: 'سحابي - متصفح',
      gameUrl: 'https://slither.io/',
      thumbnail: '',
      shortDescription: 'تنافس مباشر أونلاين بدون تحميل.',
      popularityRank: 2,
    ),
    CloudGame(
      id: 9003,
      title: 'Shell Shockers (لعب سحابي مباشر)',
      genre: 'أكشن وتصويب',
      platform: 'سحابي - متصفح',
      gameUrl: 'https://shellshock.io/',
      thumbnail: '',
      shortDescription: 'معارك أونلاين سريعة عبر البث المباشر.',
      popularityRank: 3,
    ),
    CloudGame(
      id: 9004,
      title: 'Paper.io 2 (لعب سحابي مباشر)',
      genre: 'استراتيجية وخفة',
      platform: 'سحابي - متصفح',
      gameUrl: 'https://paper-io.com/',
      thumbnail: '',
      shortDescription: 'سيطر على المساحة وتفوق على اللاعبين.',
      popularityRank: 4,
    ),
  ];

  Future<List<CloudGame>> fetchGames() async {
    final prefs = await SharedPreferences.getInstance();
    try {
      final response = await http
          .get(Uri.parse(_apiUrl))
          .timeout(const Duration(seconds: 20));
      if (response.statusCode == 200) {
        final list = jsonDecode(response.body) as List<dynamic>;
        final remoteGames = list
            .take(80)
            .toList()
            .asMap()
            .entries
            .map((e) => CloudGame.fromFreeToGameJson(
                  e.value as Map<String, dynamic>,
                  e.key + _builtinCatalog.length,
                ))
            .toList();
        final combined = [..._builtinCatalog, ...remoteGames];
        await prefs.setString(
          _cacheKey,
          jsonEncode(combined.map((g) => g.toJson()).toList()),
        );
        return combined;
      }
    } catch (_) {}

    final cached = prefs.getString(_cacheKey);
    if (cached != null && cached.isNotEmpty) {
      try {
        final decoded = jsonDecode(cached) as List<dynamic>;
        return decoded
            .map((e) => CloudGame.fromSavedJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }
    return _builtinCatalog;
  }
}

class CloudGamingApp extends StatelessWidget {
  const CloudGamingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'اللعب السحابي',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00E5FF),
          brightness: Brightness.dark,
          surface: const Color(0xFF101622),
        ),
        scaffoldBackgroundColor: const Color(0xFF0B0F17),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF101622),
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 0,
        ),
      ),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const CloudGamingHome(),
    );
  }
}

class CloudGamingHome extends StatefulWidget {
  const CloudGamingHome({super.key});

  @override
  State<CloudGamingHome> createState() => _CloudGamingHomeState();
}

class _CloudGamingHomeState extends State<CloudGamingHome> {
  final CloudGamesRepository _repository = CloudGamesRepository();
  final TextEditingController _searchController = TextEditingController();

  // الترتيب البصري في شريط التنقل السفلي:
  // اليمين (index 0): الألعاب
  // الوسط (index 1): عرض اكثر العاب مشهوره
  // اليسار (index 2): اجمع الوقت
  int _currentTabIndex = 0;

  bool _isLoggedIn = false;
  String _loginProvider = '';
  String _playerName = '';
  int _totalMinutes = 0;
  int _adsWatchedCount = 0;
  List<PlayHistoryEntry> _playHistory = [];

  List<CloudGame> _allGames = [];
  bool _isLoadingGames = true;
  String _searchQuery = '';
  bool _sortMostPopularFirst = true;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _initData() async {
    final prefs = await SharedPreferences.getInstance();
    final loggedIn = prefs.getBool('cg_logged_in') ?? false;
    final provider = prefs.getString('cg_provider') ?? '';
    final name = prefs.getString('cg_player_name') ?? '';
    final minutes = prefs.getInt('cg_total_minutes') ?? 0;
    final adsCount = prefs.getInt('cg_ads_count') ?? 0;
    final rawHistory = prefs.getString('cg_play_history') ?? '[]';

    List<PlayHistoryEntry> loadedHistory = [];
    try {
      final decoded = jsonDecode(rawHistory) as List<dynamic>;
      loadedHistory = decoded
          .map((e) => PlayHistoryEntry.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {}

    final games = await _repository.fetchGames();
    if (!mounted) return;
    setState(() {
      _isLoggedIn = loggedIn;
      _loginProvider = provider;
      _playerName = name;
      _totalMinutes = minutes;
      _adsWatchedCount = adsCount;
      _playHistory = loadedHistory;
      _allGames = games;
      _isLoadingGames = false;
    });
  }

  Future<void> _persistAccountState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('cg_logged_in', _isLoggedIn);
    await prefs.setString('cg_provider', _loginProvider);
    await prefs.setString('cg_player_name', _playerName);
    await prefs.setInt('cg_total_minutes', _totalMinutes);
    await prefs.setInt('cg_ads_count', _adsWatchedCount);
    await prefs.setString(
      'cg_play_history',
      jsonEncode(_playHistory.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> _showLoginDialog() async {
    final nameController = TextEditingController(
      text: _playerName.isNotEmpty ? _playerName : '',
    );
    String selectedMethod = 'Google';

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF151D2C),
              title: const Text('تسجيل الدخول لحساب اللاعب'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'سجّل عبر جوجل أو فيسبوك لحفظ دقائقك وسجل ألعابك:',
                    style: TextStyle(fontSize: 13.5, color: Colors.white70),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                        value: 'Google',
                        label: Text('جوجل'),
                        icon: Icon(Icons.g_mobiledata),
                      ),
                      ButtonSegment(
                        value: 'Facebook',
                        label: Text('فيسبوك'),
                        icon: Icon(Icons.facebook),
                      ),
                      ButtonSegment(
                        value: 'Guest',
                        label: Text('حساب سريع'),
                        icon: Icon(Icons.person),
                      ),
                    ],
                    selected: {selectedMethod},
                    onSelectionChanged: (set) {
                      setDialogState(() {
                        selectedMethod = set.first;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'اسم اللاعب أو البريد الإلكتروني',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('إلغاء'),
                ),
                FilledButton(
                  onPressed: () async {
                    final entered = nameController.text.trim();
                    final finalName =
                        entered.isEmpty ? 'لاعب_$selectedMethod' : entered;
                    setState(() {
                      _isLoggedIn = true;
                      _loginProvider = selectedMethod;
                      _playerName = finalName;
                    });
                    await _persistAccountState();
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('تأكيد التسجيل'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _watchAdForTenMinutes() async {
    if (!_isLoggedIn) {
      await _showLoginDialog();
      if (!_isLoggedIn) return;
    }

    int remainingSeconds = 10;
    Timer? adTimer;
    bool completed = false;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            adTimer ??= Timer.periodic(const Duration(seconds: 1), (timer) {
              if (remainingSeconds > 1) {
                setDialogState(() {
                  remainingSeconds--;
                });
              } else {
                timer.cancel();
                completed = true;
                if (ctx.mounted) Navigator.pop(ctx);
              }
            });

            return AlertDialog(
              backgroundColor: const Color(0xFF151D2C),
              title: const Row(
                children: [
                  Icon(Icons.ondemand_video, color: Color(0xFF00E5FF)),
                  SizedBox(width: 8),
                  Text('إعلان المكافأة (+10 دقائق)'),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'شاهد الإعلان حتى ينتهي العداد لتحصل على 10 دقائق لعب سحابي فورًا.',
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 18),
                  CircularProgressIndicator(
                    value: (10 - remainingSeconds) / 10,
                    color: const Color(0xFF00E5FF),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'المتبقي: $remainingSeconds ثانية',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF00E5FF),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    adTimer?.cancel();
                    Navigator.pop(ctx);
                  },
                  child: const Text('إغلاق (بدون مكافأة)'),
                ),
              ],
            );
          },
        );
      },
    );

    adTimer?.cancel();

    if (completed && mounted) {
      setState(() {
        _totalMinutes += 10;
        _adsWatchedCount += 1;
      });
      await _persistAccountState();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تمت إضافة 10 دقائق إلى رصيدك بنجاح!'),
          backgroundColor: Color(0xFF0D9488),
        ),
      );
    }
  }

  Future<void> _launchCloudGame(CloudGame game) async {
    if (!_isLoggedIn) {
      await _showLoginDialog();
      if (!_isLoggedIn) return;
    }

    if (_totalMinutes <= 0) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('رصيد الدقائق 0! اذهب إلى "اجمع الوقت" وشاهد إعلانًا للحصول على 10 دقائق.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      setState(() {
        _currentTabIndex = 2;
      });
      return;
    }

    final result = await Navigator.push<int>(
      context,
      MaterialPageRoute(
        builder: (_) => CloudEmulatorScreen(
          game: game,
          availableMinutes: _totalMinutes,
        ),
      ),
    );

    final usedMinutes = (result ?? 1).clamp(1, _totalMinutes);
    final now = DateTime.now();
    final formattedDate =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} '
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    setState(() {
      _totalMinutes = (_totalMinutes - usedMinutes).clamp(0, 999999);
      _playHistory.insert(
        0,
        PlayHistoryEntry(
          gameTitle: game.title,
          playedAt: formattedDate,
          minutesSpent: usedMinutes,
        ),
      );
    });
    await _persistAccountState();
  }

  void _openRecordsBottomSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF151D2C),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.65,
          maxChildSize: 0.9,
          minChildSize: 0.4,
          builder: (ctx, scrollController) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'سجل الألعاب واللاعبين والدقائق',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _StatItem(
                          label: 'اللاعب',
                          value: _isLoggedIn ? _playerName : 'غير مسجل',
                        ),
                        _StatItem(
                          label: 'المنصة',
                          value: _isLoggedIn ? _loginProvider : '-',
                        ),
                        _StatItem(
                          label: 'الدقائق المتبقية',
                          value: '$_totalMinutes د',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'سجل جلسات اللعب:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: _playHistory.isEmpty
                        ? const Center(
                            child: Text(
                              'لا توجد جلسات لعب مسجلة بعد. ابدأ بلعب أي لعبة الآن!',
                              style: TextStyle(color: Colors.white60),
                            ),
                          )
                        : ListView.separated(
                            controller: scrollController,
                            itemCount: _playHistory.length,
                            separatorBuilder: (_, __) => const Divider(height: 12),
                            itemBuilder: (context, index) {
                              final item = _playHistory[index];
                              return ListTile(
                                leading: const CircleAvatar(
                                  backgroundColor: Color(0xFF00E5FF),
                                  foregroundColor: Colors.black,
                                  child: Icon(Icons.sports_esports),
                                ),
                                title: Text(item.gameTitle),
                                subtitle: Text('التاريخ: ${item.playedAt}'),
                                trailing: Text(
                                  '-${item.minutesSpent} دقيقة',
                                  style: const TextStyle(
                                    color: Colors.amberAccent,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'منصة اللعب السحابي',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'السجلات',
            icon: const Icon(Icons.history_edu_rounded),
            onPressed: _openRecordsBottomSheet,
          ),
          Padding(
            padding: const EdgeInsets.only(left: 10),
            child: ActionChip(
              avatar: Icon(
                _isLoggedIn ? Icons.verified_user : Icons.login,
                size: 18,
                color: _isLoggedIn ? Colors.greenAccent : Colors.cyanAccent,
              ),
              label: Text(
                _isLoggedIn ? '$_playerName ($_totalMinutes د)' : 'سجل جوجل / حساب',
                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
              ),
              onPressed: _showLoginDialog,
            ),
          ),
        ],
      ),
      body: _isLoadingGames
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF00E5FF)),
            )
          : IndexedStack(
              index: _currentTabIndex,
              children: [
                _buildGamesTab(),
                _buildPopularityTab(),
                _buildCollectTimeTab(),
              ],
            ),
      // في وضع RTL:
      // العنصر الأول (index 0) يظهر على اليمين: الألعاب
      // العنصر الثاني (index 1) يظهر في الوسط: عرض اكثر العاب مشهوره
      // العنصر الثالث (index 2) يظهر على اليسار: اجمع الوقت
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF101622),
        indicatorColor: const Color(0xFF00E5FF).withValues(alpha: 0.22),
        selectedIndex: _currentTabIndex,
        onDestinationSelected: (idx) {
          setState(() {
            _currentTabIndex = idx;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.sports_esports_outlined),
            selectedIcon: Icon(Icons.sports_esports, color: Color(0xFF00E5FF)),
            label: 'الألعاب',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_fire_department_outlined),
            selectedIcon: Icon(Icons.local_fire_department, color: Color(0xFF00E5FF)),
            label: 'عرض اكثر العاب مشهوره',
          ),
          NavigationDestination(
            icon: Icon(Icons.access_time_outlined),
            selectedIcon: Icon(Icons.access_time_filled, color: Color(0xFF00E5FF)),
            label: 'اجمع الوقت',
          ),
        ],
      ),
    );
  }

  Widget _buildGamesTab() {
    final filtered = _allGames.where((g) {
      if (_searchQuery.isEmpty) return true;
      return g.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          g.genre.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    return Column(
      children: [
        _AccountSummaryStrip(
          isLoggedIn: _isLoggedIn,
          playerName: _playerName,
          provider: _loginProvider,
          minutes: _totalMinutes,
          onLoginTap: _showLoginDialog,
          onRecordsTap: _openRecordsBottomSheet,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: TextField(
            controller: _searchController,
            onChanged: (val) => setState(() => _searchQuery = val.trim()),
            decoration: InputDecoration(
              hintText: 'ابحث عن أي لعبة ببالك لتشغيلها سحابيًا...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              filled: true,
              fillColor: const Color(0xFF151D2C),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? const Center(child: Text('لا توجد ألعاب مطابقة لبحثك.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final game = filtered[index];
                    return Card(
                      color: const Color(0xFF151D2C),
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        leading: Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E293B),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.videogame_asset_rounded,
                            color: Color(0xFF00E5FF),
                            size: 30,
                          ),
                        ),
                        title: Text(
                          game.title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${game.genre} • التصنيف #${game.popularityRank}',
                          style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                        ),
                        trailing: FilledButton.icon(
                          onPressed: () => _launchCloudGame(game),
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: const Text('العب الآن'),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF00E5FF),
                            foregroundColor: Colors.black,
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildPopularityTab() {
    final sorted = List<CloudGame>.from(_allGames);
    sorted.sort((a, b) => _sortMostPopularFirst
        ? a.popularityRank.compareTo(b.popularityRank)
        : b.popularityRank.compareTo(a.popularityRank));

    final mostPopular = _allGames.isNotEmpty ? _allGames.first : null;
    final leastPopular = _allGames.isNotEmpty ? _allGames.last : null;

    return Column(
      children: [
        if (mostPopular != null && leastPopular != null)
          Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF151D2C),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF00E5FF).withValues(alpha: 0.35)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Icons.emoji_events, color: Colors.amber),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'أكثر لعبة شهرة: ${mostPopular.title}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.trending_down, color: Colors.orangeAccent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'أقل لعبة شهرة: ${leastPopular.title}',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(
                      value: true,
                      label: Text('الأكثر شهرة أولاً'),
                      icon: Icon(Icons.arrow_upward),
                    ),
                    ButtonSegment(
                      value: false,
                      label: Text('الأقل شهرة أولاً'),
                      icon: Icon(Icons.arrow_downward),
                    ),
                  ],
                  selected: {_sortMostPopularFirst},
                  onSelectionChanged: (sel) {
                    setState(() {
                      _sortMostPopularFirst = sel.first;
                    });
                  },
                ),
              ],
            ),
          ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: sorted.length,
            itemBuilder: (context, index) {
              final game = sorted[index];
              final isTop = game.popularityRank <= 5;
              return Card(
                color: const Color(0xFF151D2C),
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isTop ? Colors.amber : const Color(0xFF1E293B),
                    foregroundColor: isTop ? Colors.black : Colors.white,
                    child: Text('#${game.popularityRank}'),
                  ),
                  title: Text(game.title),
                  subtitle: Text(
                    isTop ? 'شعبية عالية جدًا • ${game.genre}' : 'شعبية متوسطة/منخفضة • ${game.genre}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.play_circle_fill, color: Color(0xFF00E5FF), size: 32),
                    onPressed: () => _launchCloudGame(game),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCollectTimeTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F2942), Color(0xFF151D2C)],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF00E5FF).withValues(alpha: 0.4)),
            ),
            child: Column(
              children: [
                const Icon(Icons.timer_rounded, size: 54, color: Color(0xFF00E5FF)),
                const SizedBox(height: 10),
                const Text(
                  'رصيد وقت اللعب السحابي الحالي',
                  style: TextStyle(fontSize: 16, color: Colors.white70),
                ),
                const SizedBox(height: 6),
                Text(
                  '$_totalMinutes دقيقة',
                  style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF00E5FF),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'عدد الإعلانات المشاهدة: $_adsWatchedCount إعلان',
                  style: const TextStyle(color: Colors.white60),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _watchAdForTenMinutes,
                    icon: const Icon(Icons.ondemand_video_rounded),
                    label: const Text(
                      'شاهد إعلان واحصل على 10 دقائق',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF00E5FF),
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            color: const Color(0xFF151D2C),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _isLoggedIn
                        ? 'مسجل الدخول: $_playerName ($_loginProvider)'
                        : 'لم تقم بتسجيل الدخول بعد',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'سجل عبر جوجل أو فيسبوك لحفظ الدقائق وسجل اللاعبين ومراجعة جلساتك.',
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _showLoginDialog,
                          icon: const Icon(Icons.account_circle),
                          label: Text(_isLoggedIn ? 'تغيير الحساب' : 'سجل عبر جوجل / فيسبوك'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.tonalIcon(
                          onPressed: _openRecordsBottomSheet,
                          icon: const Icon(Icons.history),
                          label: const Text('السجلات'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountSummaryStrip extends StatelessWidget {
  final bool isLoggedIn;
  final String playerName;
  final String provider;
  final int minutes;
  final VoidCallback onLoginTap;
  final VoidCallback onRecordsTap;

  const _AccountSummaryStrip({
    required this.isLoggedIn,
    required this.playerName,
    required this.provider,
    required this.minutes,
    required this.onLoginTap,
    required this.onRecordsTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 10, 12, 2),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF151D2C),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onLoginTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isLoggedIn ? 'مرحبًا، $playerName ($provider)' : 'اضغط لتسجيل الدخول (جوجل / فيسبوك)',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'الرصيد المتاح: $minutes دقيقة',
                    style: const TextStyle(color: Color(0xFF00E5FF), fontSize: 12.5),
                  ),
                ],
              ),
            ),
          ),
          TextButton.icon(
            onPressed: onRecordsTap,
            icon: const Icon(Icons.list_alt_rounded, size: 18),
            label: const Text('السجلات'),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;

  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 12)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }
}

class CloudEmulatorScreen extends StatefulWidget {
  final CloudGame game;
  final int availableMinutes;

  const CloudEmulatorScreen({
    super.key,
    required this.game,
    required this.availableMinutes,
  });

  @override
  State<CloudEmulatorScreen> createState() => _CloudEmulatorScreenState();
}

class _CloudEmulatorScreenState extends State<CloudEmulatorScreen> {
  late final WebViewController _webController;
  late int _remainingSeconds;
  Timer? _sessionTimer;
  bool _isPageLoading = true;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.availableMinutes * 60;

    _webController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (mounted) setState(() => _isPageLoading = true);
          },
          onPageFinished: (_) {
            if (mounted) setState(() => _isPageLoading = false);
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.game.gameUrl));

    _sessionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 1) {
        if (mounted) {
          setState(() {
            _remainingSeconds--;
          });
        }
      } else {
        timer.cancel();
        _exitEmulator();
      }
    });
  }

  @override
  void dispose() {
    _sessionTimer?.cancel();
    super.dispose();
  }

  void _exitEmulator() {
    _sessionTimer?.cancel();
    final totalInitialSeconds = widget.availableMinutes * 60;
    final elapsedSeconds = (totalInitialSeconds - _remainingSeconds).clamp(1, totalInitialSeconds);
    final usedMinutes = ((elapsedSeconds + 59) ~/ 60).clamp(1, widget.availableMinutes);
    Navigator.of(context).pop(usedMinutes);
  }

  String _formatClock(int totalSec) {
    final m = (totalSec ~/ 60).toString().padLeft(2, '0');
    final s = (totalSec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _exitEmulator();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(
            '${widget.game.title} • ${_formatClock(_remainingSeconds)}',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: FilledButton.icon(
                onPressed: _exitEmulator,
                icon: const Icon(Icons.exit_to_app_rounded, size: 18),
                label: const Text('الخروج من المحاكي'),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
        body: Stack(
          children: [
            WebViewWidget(controller: _webController),
            if (_isPageLoading)
              const Center(
                child: CircularProgressIndicator(color: Color(0xFF00E5FF)),
              ),
          ],
        ),
      ),
    );
  }
}
