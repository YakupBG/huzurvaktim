import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/theme/theme_provider.dart';

class CevsenEkrani extends ConsumerStatefulWidget {
  const CevsenEkrani({super.key});

  @override
  ConsumerState<CevsenEkrani> createState() => _CevsenEkraniState();
}

class _CevsenEkraniState extends ConsumerState<CevsenEkrani> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentBab = 1;
  double _fontSize = 18.0;

  static final List<Map<String, dynamic>> _cevsenBablar = [
    {
      'bab': 1,
      'arabic': 'اللَّهُمَّ إِنِّي أَسْأَلُكَ بِاسْمِكَ يَا أَللَّهُ يَا رَحْمَنُ يَا رَحِيمُ يَا كَرِيمُ يَا مُقِيمُ يَا عَظِيمُ يَا قَدِيمُ يَا عَلِيمُ يَا حَلِيمُ يَا حَكِيمُ',
      'transliteration': 'Allâhumme innî es\'eluke bisbika yâ Allâh, yâ Rahmân, yâ Rahîm, yâ Kerîm, yâ Mukîm, yâ Azîm, yâ Kadîm, yâ Alîm, yâ Halîm, yâ Hakîm.',
      'meaning': 'Allah\'ım! Senden şu isimlerinle istiyor ve yalvarıyorum: Ey her şeyin gerçek mabudu olan Allah, Ey dünyada her mahluka merhamet eden Rahman, Ey ahirette müminlere özel ikramda bulunan Rahim, Ey cömertliği sonsuz Kerim, Ey her şeyi ayakta tutan Mukim, Ey azamet sahibi Azim, Ey varlığının başlangıcı olmayan Kadim, Ey her şeyi bilen Alim, Ey hilim sahibi Halim, Ey her işi hikmetli olan Hakim!',
      'refrain': 'سُبْحَانَكَ يَا لاَ إِلَهَ إِلاَّ أَنْتَ اْلأَمَانَ اْلأَمَانَ خَلِّصْنَا مِنَ النَّارِ\nSubhâneke yâ lâ ilâhe illâ ente\'l-emâne\'l-emâne hallisnâ mine\'n-nâr.',
      'refrainMeaning': 'Sübhansın ya Rabb! Senden başka ilah yoktur. Eman ver bize, eman ver! Bizi cehennem ateşinden kurtar!',
    },
    {
      'bab': 2,
      'arabic': 'يَا سَيِّدَ السَّادَاتِ يَا مُجِيبَ الدَّعَوَاتِ يَا رَافِعَ الدَّرَجَاتِ يَا وَلِيَّ الْحَسَنَاتِ يَا غَافِرَ الْخَطِيئَاتِ',
      'transliteration': 'Yâ Seyyide\'s-sâdât, yâ Mucîbe\'d-da\'avât, yâ Râfi\'a\'d-derecât, yâ Veliyye\'l-hasenât, yâ Gâfire\'l-hatî\'ât.',
      'meaning': 'Ey efendilerin Efendisi, Ey dualara icabet eden, Ey dereceleri yükselten, Ey iyiliklerin sahibi, Ey hataları bağışlayan!',
      'refrain': 'سُبْحَانَكَ يَا لاَ إِلَهَ إِلاَّ أَنْتَ اْلأَمَانَ اْلأَمَانَ خَلِّصْنَا مِنَ النَّارِ\nSubhâneke yâ lâ ilâhe illâ ente\'l-emâne\'l-emâne hallisnâ mine\'n-nâr.',
      'refrainMeaning': 'Sübhansın ya Rabb! Senden başka ilah yoktur. Eman ver bize, eman ver! Bizi cehennem ateşinden kurtar!',
    },
    {
      'bab': 3,
      'arabic': 'يَا خَيْرَ الْغَافِرِينَ يَا خَيْرَ الْفَاتِحِينَ يَا خَيْرَ النَّاصِرِينَ يَا خَيْرَ الْحَاكِمِينَ يَا خَيْرَ الرَّازِقِينَ',
      'transliteration': 'Yâ Khayre\'l-gâfirîn, yâ Khayre\'l-fâtihîn, yâ Khayre\'n-nâsirîn, yâ Khayre\'l-hâkimîn, yâ Khayre\'r-râzikîn.',
      'meaning': 'Ey bağışlayanların en hayırlısı, Ey kapıları açanların en hayırlısı, Ey yardım edenlerin en hayırlısı, Ey hüküm verenlerin en hayırlısı, Ey rızık verenlerin en hayırlısı!',
      'refrain': 'سُبْحَانَكَ يَا لاَ إِلَهَ إِلاَّ أَنْتَ اْلأَمَانَ اْلأَمَانَ خَلِّصْنَا مِنَ النَّارِ\nSubhâneke yâ lâ ilâhe illâ ente\'l-emâne\'l-emâne hallisnâ mine\'n-nâr.',
      'refrainMeaning': 'Sübhansın ya Rabb! Senden başka ilah yoktur. Eman ver bize, eman ver! Bizi cehennem ateşinden kurtar!',
    },
  ];

  static final List<Map<String, String>> _namazTesbihati = [
    {
      'title': '1. Namaz Sonrası İstigfar & Salavat',
      'arabic': 'أَسْتَغْفِرُ اللَّهَ (3 Defa) • اللَّهُمَّ أَنْتَ السَّلاَمُ وَمِنْكَ السَّلاَمُ تَبَارَكْتَ يَا ذَا الْجَلاَلِ وَالإِكْرَامِ',
      'meaning': 'Estagfirullah (3 defa). Allah\'ım! Sen selam ve esenlik sahibisin. Selamet ve emniyet sendendir. Ey celal ve ikram sahibi Rabbimiz, sen ne yücesin!',
    },
    {
      'title': '2. Ayete\'l-Kürsî',
      'arabic': 'اللَّهُ لاَ إِلَهَ إِلاَّ هُوَ الْحَيُّ الْقَيُّومُ لاَ تَأْخُذُهُ سِنَةٌ وَلاَ نَوْمٌ...',
      'meaning': 'Allah, O\'ndan başka ilah yoktur. O diridir, kaimdir. O\'nu ne bir uyuklama tutabilir ne de uyku...',
    },
    {
      'title': '3. Otuz Üçer Tesbihler',
      'arabic': 'سُبْحَانَ اللَّهِ (33 Defa) • الْحَمْدُ لِلَّهِ (33 Defa) • اللَّهُ أَكْبَرُ (33 Defa)',
      'meaning': 'Sübhânallah (33 defa) • Elhamdülillâh (33 defa) • Allâhuekber (33 defa)',
    },
    {
      'title': '4. Kelime-i Tevhid ile Tamamlama',
      'arabic': 'لاَ إِلَهَ إِلاَّ اللَّهُ وَحْدَهُ لاَ شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
      'meaning': 'Allah\'tan başka ilah yoktur, O tektir, ortağı yoktur. Mülk O\'nundur, hamd O\'nadır. O her şeye kadirdir.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeTheme = ref.watch(themeProvider);

    return Container(
      color: activeTheme.backgroundColor,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            'Cevşen-i Kebir & Tesbihat',
            style: TextStyle(color: activeTheme.textColor, fontWeight: FontWeight.bold, fontSize: 18),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          iconTheme: IconThemeData(color: activeTheme.textColor),
          actions: [
            IconButton(
              icon: Icon(Icons.zoom_in_rounded, color: activeTheme.subtitleColor),
              tooltip: 'Yazıyı Büyüt',
              onPressed: () {
                if (_fontSize < 28) setState(() => _fontSize += 2);
              },
            ),
            IconButton(
              icon: Icon(Icons.zoom_out_rounded, color: activeTheme.subtitleColor),
              tooltip: 'Yazıyı Küçült',
              onPressed: () {
                if (_fontSize > 14) setState(() => _fontSize -= 2);
              },
            ),
          ],
          bottom: TabBar(
            controller: _tabController,
            indicatorColor: activeTheme.primaryAccent,
            labelColor: activeTheme.primaryAccent,
            unselectedLabelColor: activeTheme.subtitleColor,
            tabs: const [
              Tab(icon: Icon(Icons.auto_stories_rounded), text: 'Cevşen-i Kebir'),
              Tab(icon: Icon(Icons.mosque_rounded), text: 'Namaz Tesbihatı'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildCevsenTab(activeTheme),
            _buildTesbihatTab(activeTheme),
          ],
        ),
      ),
    );
  }

  Widget _buildCevsenTab(dynamic activeTheme) {
    final babData = _cevsenBablar.firstWhere(
      (b) => b['bab'] == _currentBab,
      orElse: () => _cevsenBablar.first,
    );

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Bab Seçici Çubuğu
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: activeTheme.cardBackground,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: activeTheme.cardBorder),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: Icon(Icons.arrow_back_ios_rounded, color: activeTheme.subtitleColor, size: 18),
                  onPressed: _currentBab > 1 ? () => setState(() => _currentBab--) : null,
                ),
                Expanded(
                  child: Text(
                    'Cevşen-i Kebir • $_currentBab. Bab',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: activeTheme.primaryAccent,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.arrow_forward_ios_rounded, color: activeTheme.subtitleColor, size: 18),
                  onPressed: _currentBab < _cevsenBablar.length ? () => setState(() => _currentBab++) : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Arapça Metin Kartı (Hayrat Hattı Estetiği)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: activeTheme.cardBackground,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: activeTheme.primaryAccent.withValues(alpha: 0.4), width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: Text(
                      babData['arabic'],
                      style: TextStyle(
                        fontSize: _fontSize + 4,
                        height: 2.0,
                        color: activeTheme.primaryAccent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Divider(color: activeTheme.cardBorder),
                const SizedBox(height: 8),

                // Okunuş
                Text(
                  babData['transliteration'],
                  style: TextStyle(
                    fontSize: _fontSize - 2,
                    height: 1.5,
                    fontStyle: FontStyle.italic,
                    color: activeTheme.subtitleColor,
                  ),
                ),
                const SizedBox(height: 14),

                // Türkçe Meali
                Text(
                  babData['meaning'],
                  style: TextStyle(
                    fontSize: _fontSize - 3,
                    height: 1.5,
                    color: activeTheme.textColor,
                  ),
                ),
                const SizedBox(height: 20),

                // Nakarat Bölümü (Sübhâneke yâ lâ ilâhe illâ ente...)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: activeTheme.primaryAccent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: activeTheme.primaryAccent.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    children: [
                      Text(
                        babData['refrain'],
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: _fontSize - 2,
                          color: activeTheme.primaryAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        babData['refrainMeaning'],
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11, color: activeTheme.subtitleColor),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Paylaş Butonu
          ElevatedButton.icon(
            icon: Icon(Icons.share_rounded, color: activeTheme.onPrimary),
            label: Text('Bu Babı Paylaş', style: TextStyle(color: activeTheme.onPrimary, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: activeTheme.primaryAccent,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () {
              Share.share(
                '🕌 Cevşen-i Kebir - $_currentBab. Bab\n\n'
                '${babData['arabic']}\n\n'
                'Meal: ${babData['meaning']}\n\n'
                'Huzur Vaktim Ezan Vakitleri Uygulamasından Paylaşıldı',
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTesbihatTab(dynamic activeTheme) {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: _namazTesbihati.length,
      itemBuilder: (context, index) {
        final item = _namazTesbihati[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: activeTheme.cardBackground,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: activeTheme.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item['title']!,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: activeTheme.primaryAccent,
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text(
                    item['arabic']!,
                    style: TextStyle(
                      fontSize: _fontSize + 2,
                      height: 1.8,
                      color: activeTheme.primaryAccent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                item['meaning']!,
                style: TextStyle(
                  fontSize: _fontSize - 3,
                  height: 1.4,
                  color: activeTheme.textColor,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
