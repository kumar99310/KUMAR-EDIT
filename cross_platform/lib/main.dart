import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:record/record.dart';
import 'voice_file_stub.dart' if (dart.library.io) 'voice_file_io.dart' as voice_files;
import 'video_controller_stub.dart' if (dart.library.io) 'video_controller_io.dart' as media;

void main() => runApp(const KumarEditApp());

const _bg = Color(0xFF0B0A13);
const _panel = Color(0xFF171426);
const _purple = Color(0xFF9B7BFF);
const _muted = Color(0xFFAAA5BC);

class KumarEditApp extends StatefulWidget {
  const KumarEditApp({super.key});
  @override
  State<KumarEditApp> createState() => _KumarEditAppState();
}

class _KumarEditAppState extends State<KumarEditApp> {
  ThemeMode mode = ThemeMode.dark;
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'KUMAR EDIT',
    themeMode: mode,
    theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: _purple), scaffoldBackgroundColor: const Color(0xFFF5F3FA)),
    darkTheme: ThemeData(useMaterial3: true, brightness: Brightness.dark, colorScheme: ColorScheme.fromSeed(seedColor: _purple, brightness: Brightness.dark), scaffoldBackgroundColor: _bg, cardColor: _panel),
    home: StudioShell(mode: mode, onModeChanged: (v) => setState(() => mode = v)),
  );
}

class StudioShell extends StatefulWidget {
  final ThemeMode mode;
  final ValueChanged<ThemeMode> onModeChanged;
  const StudioShell({super.key, required this.mode, required this.onModeChanged});
  @override
  State<StudioShell> createState() => _StudioShellState();
}

class _StudioShellState extends State<StudioShell> {
  int index = 0;
  final pages = const ['Studio', 'AI Create', 'Projects', 'Audio', 'Settings', 'Editor'];
  @override
  Widget build(BuildContext context) {
    final page = switch (index) {
      1 => const CreatePage(),
      2 => const ProjectsPage(),
      3 => const AudioPage(),
      4 => SettingsPage(mode: widget.mode, onChanged: widget.onModeChanged),
      5 => const EditorPage(),
      _ => const DashboardPage(),
    };
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [Container(width: 34, height: 34, decoration: BoxDecoration(gradient: const LinearGradient(colors: [_purple, Color(0xFF5B3CC4)]), borderRadius: BorderRadius.circular(11)), child: const Icon(Icons.movie_filter_rounded, color: Colors.white, size: 20)), const SizedBox(width: 10), const Text('KUMAR EDIT', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.1))]),
        actions: [IconButton(tooltip: 'Notifications', onPressed: () => _message(context, 'You are all caught up.'), icon: const Icon(Icons.notifications_none_rounded)), const SizedBox(width: 6)],
      ),
      body: SafeArea(child: page),
      bottomNavigationBar: NavigationBar(selectedIndex: index, onDestinationSelected: (v) => setState(() => index = v), destinations: const [
        NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'Studio'),
        NavigationDestination(icon: Icon(Icons.auto_awesome), label: 'AI Create'),
        NavigationDestination(icon: Icon(Icons.folder_copy_outlined), label: 'Projects'),
        NavigationDestination(icon: Icon(Icons.graphic_eq_rounded), label: 'Audio'),
        NavigationDestination(icon: Icon(Icons.tune_rounded), label: 'Settings'),
        NavigationDestination(icon: Icon(Icons.movie_outlined), label: 'Editor'),
      ]),
    );
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.fromLTRB(18, 12, 18, 28), children: [
    Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(borderRadius: BorderRadius.circular(26), gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF35205F), Color(0xFF171329), Color(0xFF11101A)]), border: Border.all(color: _purple.withValues(alpha: .35))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('YOUR CREATIVE SPACE', style: TextStyle(color: Color(0xFFD4C6FF), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 2)),
      const SizedBox(height: 14),
      const Text('Your ideas.\nYour next masterpiece.', style: TextStyle(fontSize: 29, height: 1.13, fontWeight: FontWeight.w900)),
      const SizedBox(height: 10),
      const Text('Create, edit and produce videos in one studio.', style: TextStyle(color: Colors.white70)),
      const SizedBox(height: 20),
      FilledButton.icon(onPressed: () => _message(context, 'Open AI Create from the bottom navigation.'), icon: const Icon(Icons.auto_awesome), label: const Text('Start creating')),
    ])),
    const SizedBox(height: 24),
    const _SectionTitle('YOUR WORKSPACE', 'Choose a tool to get started'),
    const SizedBox(height: 12),
    const _ToolCard(icon: Icons.auto_awesome, title: 'AI Video Generator', detail: 'Turn prompts and images into video concepts.', tag: 'AI STUDIO'),
    const _ToolCard(icon: Icons.video_settings_rounded, title: 'Manual Video Editor', detail: 'Plan a timeline with professional editing tools.', tag: 'EDITOR'),
    const _ToolCard(icon: Icons.folder_copy_outlined, title: 'My Projects', detail: 'Your creative work, drafts and exports.', tag: 'LIBRARY'),
    const _ToolCard(icon: Icons.graphic_eq_rounded, title: 'Audio Studio', detail: 'Voice, music and sound workflow.', tag: 'SOUND'),
    const SizedBox(height: 18),
    const _SectionTitle('QUICK START', 'A simple creative workflow'),
    const SizedBox(height: 12),
    const _StepTile(number: '01', title: 'Describe your idea', detail: 'Write a prompt or choose your images.'),
    const _StepTile(number: '02', title: 'Build your scenes', detail: 'Plan visuals, narration and captions.'),
    const _StepTile(number: '03', title: 'Edit and export', detail: 'Review your work before rendering.'),
  ]);
}

class CreatePage extends StatefulWidget {
  const CreatePage({super.key});
  @override State<CreatePage> createState() => _CreatePageState();
}
class _CreatePageState extends State<CreatePage> {
  final prompt = TextEditingController();
  String format = 'YouTube Shorts', duration = '60 seconds', quality = '1080p', voice = 'Hindi', style = 'Cinematic', mood = 'Inspiring';
  bool captions = true, saving = false;
  Map<String, dynamic>? draft;
  @override void dispose() { prompt.dispose(); super.dispose(); }
  Future<void> _prepare() async {
    final idea = prompt.text.trim();
    if (idea.length < 8) { _message(context, 'Please describe your video idea first.'); return; }
    final scenes = <Map<String, String>>[
      {'title':'Opening hook','visual':'A striking opening shot introducing: '+idea,'voice':'Open with a short question or bold statement.'},
      {'title':'Set the scene','visual':'Establish the subject and location with a wide shot, then a medium shot.','voice':'Introduce the topic in simple language.'},
      {'title':'Main moment','visual':'Use close-ups, detail shots and a smooth tracking movement.','voice':'Explain the most important point or action.'},
      {'title':'Payoff','visual':'Reveal the result with a cinematic hero shot and supporting cutaways.','voice':'Deliver the central takeaway clearly.'},
      {'title':'Closing','visual':'Finish with a clean frame for logo, title or call to action.','voice':'Invite viewers to follow, share or take the next step.'},
    ];
    setState(() { draft = {'id':DateTime.now().microsecondsSinceEpoch.toString(),'title':idea.length>48?idea.substring(0,48)+'…':idea,'prompt':idea,'format':format,'duration':duration,'quality':quality,'voice':voice,'style':style,'mood':mood,'captions':captions,'scenes':scenes,'script':scenes.map((s)=>s['voice']).join(' '),'createdAt':DateTime.now().toIso8601String()}; });
  }
  Future<void> _save() async {
    if (draft == null || saving) return; setState(()=>saving=true);
    try { final p=await SharedPreferences.getInstance(); final raw=p.getString('creative_projects_v1'); final list=raw==null?<dynamic>[]:jsonDecode(raw) as List<dynamic>; list.insert(0,draft); await p.setString('creative_projects_v1',jsonEncode(list.take(100).toList())); if(mounted)_message(context,'Storyboard saved in My Projects.'); }
    catch(_){if(mounted)_message(context,'Could not save project.');} finally {if(mounted)setState(()=>saving=false);}
  }
  Widget _drop(String label,String value,List<String> options,ValueChanged<String> changed)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[_FieldLabel(label),DropdownButtonFormField<String>(value:value,isExpanded:true,items:options.map((v)=>DropdownMenuItem(value:v,child:Text(v,overflow:TextOverflow.ellipsis))).toList(),onChanged:(v){if(v!=null)changed(v);},decoration:const InputDecoration(border:OutlineInputBorder(),contentPadding:EdgeInsets.symmetric(horizontal:12,vertical:12)))]);
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(18),children:[
    const _PageHeading('AI Video Creator','Prepare a complete video brief, narration draft and scene-by-scene storyboard.'),const SizedBox(height:16),
    _Panel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const _FieldLabel('YOUR VIDEO IDEA'),TextField(controller:prompt,minLines:3,maxLines:6,decoration:const InputDecoration(hintText:'Describe the video you want to create…',border:OutlineInputBorder())),const SizedBox(height:12),
      _drop('FORMAT',format,['YouTube Shorts','YouTube 16:9','Instagram Reels','Square 1:1','Cinematic 21:9'],(v)=>setState(()=>format=v)),const SizedBox(height:10),
      Row(children:[Expanded(child:_drop('DURATION',duration,['30 seconds','60 seconds','90 seconds','3 minutes'],(v)=>setState(()=>duration=v))),const SizedBox(width:8),Expanded(child:_drop('QUALITY TARGET',quality,['720p','1080p','1440p','4K (if supported)'],(v)=>setState(()=>quality=v)))]),const SizedBox(height:10),
      Row(children:[Expanded(child:_drop('VISUAL STYLE',style,['Cinematic','Realistic','Documentary','Travel film','Product advert','Social media'],(v)=>setState(()=>style=v))),const SizedBox(width:8),Expanded(child:_drop('MOOD',mood,['Inspiring','Dramatic','Energetic','Peaceful','Professional','Emotional'],(v)=>setState(()=>mood=v)))]),const SizedBox(height:10),
      _drop('VOICE LANGUAGE',voice,['Hindi','English','Bengali','No voice'],(v)=>setState(()=>voice=v)),SwitchListTile(contentPadding:EdgeInsets.zero,title:const Text('Plan subtitles / captions'),value:captions,onChanged:(v)=>setState(()=>captions=v)),
      SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:_prepare,icon:const Icon(Icons.auto_awesome),label:const Text('Create script and storyboard'))),
    ])),
    if(draft!=null)...[const SizedBox(height:14),_Panel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('VIDEO PLAN',style:TextStyle(color:_purple,fontWeight:FontWeight.w900)),const SizedBox(height:6),Text(draft!['title'],style:const TextStyle(fontWeight:FontWeight.bold,fontSize:18)),Text('${draft!['format']} • ${draft!['duration']} • ${draft!['style']} • ${draft!['mood']}',style:const TextStyle(color:_muted,fontSize:11)),const Divider(height:20),
      const Text('Narration draft',style:TextStyle(fontWeight:FontWeight.bold)),Text(draft!['script']),const Divider(height:20),const Text('Storyboard',style:TextStyle(fontWeight:FontWeight.bold)),
      ...(draft!['scenes'] as List<dynamic>).map((s)=>ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.movie_filter_outlined,color:_purple),title:Text(s['title'],style:const TextStyle(fontWeight:FontWeight.bold,fontSize:13)),subtitle:Text('${s['visual']}\nVoice: ${s['voice']}',style:const TextStyle(color:_muted,fontSize:11)))),
      SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:saving?null:_save,icon:const Icon(Icons.save),label:Text(saving?'Saving…':'Save to My Projects'))),
    ]))],
    const SizedBox(height:12),const Text('This creates a local script and storyboard draft. Actual AI video, image-to-video and AI voice rendering require a connected AI provider and backend; this screen does not claim to render a video.',style:TextStyle(color:_muted,fontSize:11)),
  ]);
}

class EditorPage extends StatefulWidget {
  const EditorPage({super.key});
  @override
  State<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends State<EditorPage> {
  String? fileName;
  String? filePath;
  int fileSize = 0;
  bool loading = true;
  bool importing = false;
  bool exporting = false;
  String? exportResultPath;
  String? musicTrackPath;
  VideoPlayerController? player;
  bool previewError = false;
  double trimStart = 0;
  double trimEnd = 1;
  final List<Duration> splitMarkers = [];
  String exportResolution = '1080p';
  String exportFrameRate = '30 FPS';
  String exportAspect = '9:16 Shorts / Reels';
  String exportFormat = 'MP4';
  double previewSpeed = 1.0;
  double exportMusicVolume = 0.8;
  double exportVoiceVolume = 1.0;
  double exportFadeIn = 1.0;
  double exportFadeOut = 1.0;
  bool exportVideoAudioEnabled = true;
  bool exportMusicEnabled = true;
  String? recordedVoicePath;
  bool exportRecordedVoiceEnabled = true;
  double exportRecordedVoiceVolume = 1.0;
  double exportRecordedVoiceOffset = 0.0;

  @override
  void initState() {
    super.initState();
    _loadRecent();
  }

  Future<void> _loadRecent() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      fileName = prefs.getString('editor_recent_name');
      filePath = prefs.getString('editor_recent_path');
      fileSize = prefs.getInt('editor_recent_size') ?? 0;
      trimStart = prefs.getDouble('editor_trim_start') ?? 0;
      trimEnd = prefs.getDouble('editor_trim_end') ?? 1;
      exportResolution = prefs.getString('editor_export_resolution') ?? '1080p';
      exportFrameRate = prefs.getString('editor_export_fps') ?? '30 FPS';
      exportAspect = prefs.getString('editor_export_aspect') ?? '9:16 Shorts / Reels';
      exportFormat = prefs.getString('editor_export_format') ?? 'MP4';
      previewSpeed = prefs.getDouble('editor_preview_speed') ?? 1.0;
      musicTrackPath = prefs.getString('audio_selected_music_track');
      exportMusicVolume = prefs.getDouble('audio_music_volume') ?? 0.8;
      exportVoiceVolume = prefs.getDouble('audio_voice_volume') ?? 1.0;
      exportFadeIn = prefs.getDouble('audio_fade_in_seconds') ?? 1.0;
      exportFadeOut = prefs.getDouble('audio_fade_out_seconds') ?? 1.0;
      exportVideoAudioEnabled = prefs.getBool('audio_lane_video_enabled') ?? true;
      exportMusicEnabled = prefs.getBool('audio_lane_music_enabled') ?? true;
      recordedVoicePath = prefs.getString('audio_recorded_voice_path');
      exportRecordedVoiceEnabled = prefs.getBool('audio_lane_voice_enabled') ?? true;
      exportRecordedVoiceVolume = prefs.getDouble('audio_recorded_voice_volume') ?? 1.0;
      exportRecordedVoiceOffset = prefs.getDouble('audio_recorded_voice_offset') ?? 0.0;
      splitMarkers
        ..clear()
        ..addAll((prefs.getStringList('editor_split_markers') ?? [])
            .map((value) => int.tryParse(value))
            .whereType<int>()
            .map((milliseconds) => Duration(milliseconds: milliseconds)));
      loading = false;
    });
    if (filePath != null) _openPreview(filePath!);
  }

  Future<void> _openPreview(String path) async {
    final old = player;
    player = null;
    trimStart = 0;
    trimEnd = 1;
    splitMarkers.clear();
    await old?.dispose();
    if (!mounted) return;
    setState(() => previewError = false);
    try {
      final next = media.createVideoController(path);
      await next.initialize();
      if (!mounted) { await next.dispose(); return; }
      setState(() => player = next);
    } catch (_) {
      if (mounted) setState(() => previewError = true);
    }
  }

  @override
  void dispose() {
    player?.dispose();
    super.dispose();
  }

  Future<void> _importVideo() async {
    setState(() => importing = true);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.video,
        allowMultiple: false,
      );
      if (result == null || result.files.isEmpty) return;
      final selected = result.files.single;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('editor_recent_name', selected.name);
      if (selected.path != null) {
        await prefs.setString('editor_recent_path', selected.path!);
      }
      await prefs.setInt('editor_recent_size', selected.size);
      if (!mounted) return;
      await prefs.remove('editor_trim_start');
      await prefs.remove('editor_trim_end');
      await prefs.remove('editor_split_markers');
      setState(() {
        trimStart = 0;
        trimEnd = 1;
        splitMarkers.clear();
        fileName = selected.name;
        filePath = selected.path;
        fileSize = selected.size;
      });
      if (selected.path != null) await _openPreview(selected.path!);
      _message(context, 'Video added to your local editing workspace.');
    } catch (e) {
      if (mounted) _message(context, 'Could not import video. Please try another file.');
    } finally {
      if (mounted) setState(() => importing = false);
    }
  }

  Future<void> _clearRecent() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('editor_recent_name');
    await prefs.remove('editor_recent_path');
    await prefs.remove('editor_recent_size');
    await prefs.remove('editor_trim_start');
    await prefs.remove('editor_trim_end');
    await prefs.remove('editor_split_markers');
    final old = player;
    player = null;
    await old?.dispose();
    if (!mounted) return;
    setState(() { fileName = null; filePath = null; fileSize = 0; previewError = false; });
  }

  Future<void> _saveEditPlan() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('editor_trim_start', trimStart);
    await prefs.setDouble('editor_trim_end', trimEnd);
    await prefs.setStringList(
      'editor_split_markers',
      splitMarkers.map((marker) => marker.inMilliseconds.toString()).toList(),
    );
    if (mounted) _message(context, 'Timeline plan saved on this device.');
  }

  Future<void> _exportTrimmedVideo() async {
    if (filePath == null || player == null || !player!.value.isInitialized) {
      _message(context, 'Please import and preview a video first.');
      return;
    }
    final durationMs = player!.value.duration.inMilliseconds;
    final startMs = (durationMs * trimStart).round();
    final endMs = (durationMs * trimEnd).round();
    if (endMs <= startMs) {
      _message(context, 'Choose a valid trim range before exporting.');
      return;
    }
    setState(() { exporting = true; exportResultPath = null; });
    try {
      final directory = await getApplicationDocumentsDirectory();
      final outputPath = '${directory.path}/KUMAR_EDIT_${DateTime.now().millisecondsSinceEpoch}.mp4';
      final includeMusic = musicTrackPath != null && exportMusicEnabled;
      final includeRecordedVoice = recordedVoicePath != null && exportRecordedVoiceEnabled;
      final result = await const MethodChannel('kumar_edit/media_export').invokeMethod<String>(
        includeMusic || includeRecordedVoice ? 'exportVideoWithMusic' : 'exportTrimmedVideo',
        {
          'sourcePath': filePath,
          'outputPath': outputPath,
          'startMs': startMs,
          'endMs': endMs,
          'speed': previewSpeed,
          'musicVolume': exportMusicVolume,
          'voiceVolume': exportVideoAudioEnabled ? exportVoiceVolume : 0.0,
          'fadeInSeconds': exportFadeIn,
          'fadeOutSeconds': exportFadeOut,
          if (includeMusic) 'musicPath': musicTrackPath,
          if (includeRecordedVoice) 'recordedVoicePath': recordedVoicePath,
          'recordedVoiceVolume': exportRecordedVoiceVolume,
          'recordedVoiceOffsetMs': (exportRecordedVoiceOffset * 1000).round(),
        },
      );
      if (!mounted) return;
      setState(() => exportResultPath = result ?? outputPath);
      _message(context, includeMusic && includeRecordedVoice ? 'Video, music and narration exported. Check Movies > KUMAR EDIT.' : includeMusic ? 'Video with background music exported. Check Movies > KUMAR EDIT.' : includeRecordedVoice ? 'Video with narration exported. Check Movies > KUMAR EDIT.' : 'Video exported. Check Movies > KUMAR EDIT.');
    } on PlatformException catch (e) {
      if (mounted) _message(context, 'Export failed: ${e.message ?? 'Please try another video.'}');
    } on MissingPluginException {
      if (mounted) _message(context, 'Native video export is available in the Android APK, not in the web preview.');
    } catch (_) {
      if (mounted) _message(context, 'Could not export this video. Check storage and video compatibility.');
    } finally {
      if (mounted) setState(() => exporting = false);
    }
  }

  Future<void> _saveAudioMixSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('audio_music_volume', exportMusicVolume);
    await prefs.setDouble('audio_voice_volume', exportVoiceVolume);
    await prefs.setBool('audio_lane_video_enabled', exportVideoAudioEnabled);
    await prefs.setBool('audio_lane_music_enabled', exportMusicEnabled);
    await prefs.setBool('audio_lane_voice_enabled', exportRecordedVoiceEnabled);
    await prefs.setDouble('audio_recorded_voice_volume', exportRecordedVoiceVolume);
    await prefs.setDouble('audio_recorded_voice_offset', exportRecordedVoiceOffset);
    if (mounted) _message(context, 'Audio mix settings saved on this device.');
  }

  Future<void> _saveExportSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('editor_export_resolution', exportResolution);
    await prefs.setString('editor_export_fps', exportFrameRate);
    await prefs.setString('editor_export_aspect', exportAspect);
    await prefs.setString('editor_export_format', exportFormat);
    if (mounted) _message(context, 'Export preferences saved on this device. Rendering is not enabled yet.');
  }

  String _timeLabel(Duration value) {
    final minutes = value.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = value.inSeconds.remainder(60).toString().padLeft(2, '0');
    final hours = value.inHours;
    return hours > 0 ? '$hours:$minutes:$seconds' : '$minutes:$seconds';
  }

  String get _sizeLabel {
    if (fileSize >= 1024 * 1024) return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} MB';
    if (fileSize >= 1024) return '${(fileSize / 1024).toStringAsFixed(1)} KB';
    return '$fileSize bytes';
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(18),
    children: [
      const _PageHeading('Video Editor', 'Import a video and prepare your local editing workspace.'),
      const SizedBox(height: 18),
      _Panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const _FieldLabel('MEDIA SOURCE'),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _purple.withValues(alpha: .45), style: BorderStyle.solid),
            color: _purple.withValues(alpha: .06),
          ),
          child: Column(children: [
            const Icon(Icons.video_library_outlined, size: 46, color: _purple),
            const SizedBox(height: 10),
            const Text('Import a video from your device', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            const Text('Choose a video file to start your project.', style: TextStyle(color: _muted, fontSize: 12)),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: importing ? null : _importVideo,
              icon: importing
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.add),
              label: Text(importing ? 'Importing...' : 'Choose video'),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        if (loading)
          const Center(child: CircularProgressIndicator())
        else if (fileName != null)
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (player != null && player!.value.isInitialized)
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              AspectRatio(aspectRatio: player!.value.aspectRatio > 0 ? player!.value.aspectRatio : 16 / 9, child: ClipRRect(borderRadius: BorderRadius.circular(14), child: VideoPlayer(player!))),
              const SizedBox(height: 8),
              ValueListenableBuilder<VideoPlayerValue>(
                valueListenable: player!,
                builder: (context, value, child) {
                  final totalMs = value.duration.inMilliseconds;
                  final currentMs = value.position.inMilliseconds.clamp(0, totalMs > 0 ? totalMs : 1);
                  return Column(children: [
                    Slider(
                      min: 0,
                      max: totalMs > 0 ? totalMs.toDouble() : 1,
                      value: currentMs.toDouble(),
                      onChanged: totalMs <= 0 ? null : (v) => player!.seekTo(Duration(milliseconds: v.round())),
                    ),
                    Row(children: [
                      IconButton(
                        tooltip: value.isPlaying ? 'Pause' : 'Play',
                        onPressed: () => value.isPlaying ? player!.pause() : player!.play(),
                        icon: Icon(value.isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill, size: 32, color: _purple),
                      ),
                      Text(_timeLabel(value.position), style: const TextStyle(fontSize: 12, color: _muted)),
                      const Spacer(),
                      Text(_timeLabel(value.duration), style: const TextStyle(fontSize: 12, color: _muted)),
                    ]),
                  ]);
                },
              ),
            ])
          else if (previewError)
            const Padding(padding: EdgeInsets.all(12), child: Text('Preview could not be opened. Re-import the video or check its format.', style: TextStyle(color: _muted)))
          else if (filePath != null)
            const Padding(padding: EdgeInsets.all(12), child: Center(child: CircularProgressIndicator()))
          else
            const SizedBox.shrink(),
          if (player != null && player!.value.isInitialized) ...[
            const SizedBox(height: 14),
            const _FieldLabel('PREVIEW PLAYBACK SPEED'),
            DropdownButtonFormField<double>(
              value: previewSpeed,
              decoration: const InputDecoration(labelText: 'Slow motion / Fast motion', border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(value: 0.25, child: Text('0.25× • Very slow')),
                DropdownMenuItem(value: 0.5, child: Text('0.5× • Slow motion')),
                DropdownMenuItem(value: 0.75, child: Text('0.75× • Smooth slow')),
                DropdownMenuItem(value: 1.0, child: Text('1.0× • Normal')),
                DropdownMenuItem(value: 1.25, child: Text('1.25× • Fast')),
                DropdownMenuItem(value: 1.5, child: Text('1.5× • Faster')),
                DropdownMenuItem(value: 2.0, child: Text('2.0× • Double speed')),
              ],
              onChanged: (v) async {
                if (v == null) return;
                setState(() => previewSpeed = v);
                await player?.setPlaybackSpeed(v);
                final prefs = await SharedPreferences.getInstance();
                await prefs.setDouble('editor_preview_speed', v);
              },
            ),
            const SizedBox(height: 6),
            const Text('Selected playback speed is applied to the exported MP4 as well as the preview.', style: TextStyle(color: _muted, fontSize: 11)),
            const SizedBox(height: 14),
            const _FieldLabel('TIMELINE • TRIM RANGE'),
            Text('Select the portion you want to keep', style: TextStyle(color: _muted, fontSize: 12)),
            RangeSlider(
              min: 0,
              max: 1,
              divisions: 100,
              values: RangeValues(trimStart.clamp(0.0, 1.0).toDouble(), trimEnd.clamp(trimStart, 1.0).toDouble()),
              labels: RangeLabels(
                _timeLabel(Duration(milliseconds: (player!.value.duration.inMilliseconds * trimStart).round())),
                _timeLabel(Duration(milliseconds: (player!.value.duration.inMilliseconds * trimEnd).round())),
              ),
              onChanged: (range) => setState(() { trimStart = range.start; trimEnd = range.end; }),
            ),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('IN  ${_timeLabel(Duration(milliseconds: (player!.value.duration.inMilliseconds * trimStart).round()))}', style: const TextStyle(color: _muted, fontSize: 11)),
              Text('OUT  ${_timeLabel(Duration(milliseconds: (player!.value.duration.inMilliseconds * trimEnd).round()))}', style: const TextStyle(color: _muted, fontSize: 11)),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: OutlinedButton.icon(
                onPressed: () {
                  final position = player!.value.position;
                  if (position <= Duration.zero || position >= player!.value.duration) {
                    _message(context, 'Play the video and pause at the point where you want a split.');
                    return;
                  }
                  setState(() {
                    if (!splitMarkers.contains(position)) {
                      splitMarkers.add(position);
                      splitMarkers.sort((a, b) => a.compareTo(b));
                    }
                  });
                },
                icon: const Icon(Icons.content_cut),
                label: const Text('Add split point'),
              )),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Clear split points',
                onPressed: splitMarkers.isEmpty ? null : () => setState(() => splitMarkers.clear()),
                icon: const Icon(Icons.delete_outline),
              ),
            ]),
            if (splitMarkers.isNotEmpty)
              Wrap(spacing: 6, runSpacing: 4, children: splitMarkers.map((marker) => Chip(
                label: Text(_timeLabel(marker)),
                onDeleted: () => setState(() => splitMarkers.remove(marker)),
              )).toList()),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _saveEditPlan,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save timeline plan'),
              ),
            ),
            const SizedBox(height: 6),
            const Text('Trim range and selected speed can be exported as an MP4 on Android. Split markers are saved as an edit plan and are not yet rendered as separate clips.', style: TextStyle(color: _muted, fontSize: 11)),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            const _FieldLabel('AUDIO MIXER • TRACK CONTROLS'),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Original video audio'),
              subtitle: const Text('Enable or mute the sound from your video'),
              value: exportVideoAudioEnabled,
              onChanged: (v) => setState(() => exportVideoAudioEnabled = v),
            ),
            Text('Original audio volume · ${(exportVoiceVolume * 100).round()}%', style: const TextStyle(fontSize: 12, color: _muted)),
            Slider(value: exportVoiceVolume, onChanged: exportVideoAudioEnabled ? (v) => setState(() => exportVoiceVolume = v) : null),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Background music'),
              subtitle: Text(musicTrackPath == null ? 'Select a track in Audio Studio first' : musicTrackPath!.split('/').last),
              value: exportMusicEnabled,
              onChanged: (v) => setState(() => exportMusicEnabled = v),
            ),
            Text('Music volume · ${(exportMusicVolume * 100).round()}%', style: const TextStyle(fontSize: 12, color: _muted)),
            Slider(value: exportMusicVolume, onChanged: exportMusicEnabled ? (v) => setState(() => exportMusicVolume = v) : null),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _saveAudioMixSettings,
                icon: const Icon(Icons.graphic_eq),
                label: const Text('Save audio mix settings'),
              ),
            ),
            const Divider(height: 22),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Recorded narration track'),
              subtitle: Text(recordedVoicePath == null ? 'Record narration in Audio Studio first' : recordedVoicePath!.split('/').last),
              value: exportRecordedVoiceEnabled,
              onChanged: recordedVoicePath == null ? null : (v) => setState(() => exportRecordedVoiceEnabled = v),
            ),
            Text('Narration volume · ${(exportRecordedVoiceVolume * 100).round()}%', style: const TextStyle(fontSize: 12, color: _muted)),
            Slider(value: exportRecordedVoiceVolume, onChanged: exportRecordedVoiceEnabled ? (v) => setState(() => exportRecordedVoiceVolume = v) : null),
            Text('Narration start position · ${exportRecordedVoiceOffset.toStringAsFixed(1)} sec', style: const TextStyle(fontSize: 12, color: _muted)),
            Slider(min: 0, max: 120, divisions: 120, value: exportRecordedVoiceOffset.clamp(0.0, 120.0), onChanged: exportRecordedVoiceEnabled ? (v) => setState(() => exportRecordedVoiceOffset = v) : null),
            const Text('Narration is placed after the selected start delay. If it extends beyond the video, the export engine may need to trim it.', style: TextStyle(color: _muted, fontSize: 11)),
            const SizedBox(height: 16),
            const _FieldLabel('EXPORT PREFERENCES'),
            DropdownButtonFormField<String>(
              value: exportResolution,
              decoration: const InputDecoration(labelText: 'Resolution'),
              items: ['720p', '1080p', '1440p', '4K'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
              onChanged: (v) => setState(() => exportResolution = v ?? exportResolution),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: exportFrameRate,
              decoration: const InputDecoration(labelText: 'Frame rate'),
              items: ['24 FPS', '25 FPS', '30 FPS', '60 FPS'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
              onChanged: (v) => setState(() => exportFrameRate = v ?? exportFrameRate),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: exportAspect,
              decoration: const InputDecoration(labelText: 'Video format / aspect'),
              items: ['9:16 Shorts / Reels', '16:9 YouTube', '1:1 Square', '4:5 Portrait', '21:9 Cinematic'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
              onChanged: (v) => setState(() => exportAspect = v ?? exportAspect),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: exportFormat,
              decoration: const InputDecoration(labelText: 'File type'),
              items: ['MP4', 'MOV'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
              onChanged: (v) => setState(() => exportFormat = v ?? exportFormat),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _saveExportSettings,
                icon: const Icon(Icons.tune),
                label: const Text('Save export preferences'),
              ),
            ),
            const Text('Resolution, frame rate, aspect ratio and MOV are saved as preferences. The first export engine currently renders trimmed MP4 using the source video settings.', style: TextStyle(color: _muted, fontSize: 11)),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: exporting ? null : _exportTrimmedVideo,
                icon: exporting
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.movie_creation_outlined),
                label: Text(exporting ? 'Exporting MP4...' : 'Export trimmed MP4'),
              ),
            ),
            if (exportResultPath != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: SelectableText(exportResultPath!.startsWith('content://') ? 'Saved in Movies / KUMAR EDIT' : 'Saved to: $exportResultPath', style: const TextStyle(color: _muted, fontSize: 11)),
              ),

          ],
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(color: _purple.withValues(alpha: .09), borderRadius: BorderRadius.circular(14)),
            child: Row(children: [
              const Icon(Icons.movie_rounded, color: _purple, size: 30),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(fileName!, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 3),
                Text(_sizeLabel, style: const TextStyle(color: _muted, fontSize: 12)),
                if (filePath == null) const Text('File path unavailable after app restart; re-import to edit.', style: TextStyle(color: _muted, fontSize: 11)),
              ])),
              IconButton(tooltip: 'Remove recent file', onPressed: _clearRecent, icon: const Icon(Icons.close)),
            ]),
          ),
          ] )
        else
          const Text('No video imported yet.', style: TextStyle(color: _muted)),
      ])),
      const SizedBox(height: 16),
      const _SectionTitle('EDITING WORKSPACE', 'Editing engine integration is the next development stage'),
      const SizedBox(height: 10),
      const _StepTile(number: '01', title: 'Import media', detail: 'Select a video from your phone.'),
      const _StepTile(number: '02', title: 'Preview and seek', detail: 'Play, pause, and move through the video using the seek bar.'),
      const _StepTile(number: '03', title: 'Export', detail: 'Rendering will be enabled after the native media engine is integrated.'),
      const SizedBox(height: 8),
      const Text('Your recent import name and file details are saved locally on this device. The original video is not uploaded.', style: TextStyle(color: _muted, fontSize: 12)),
    ],
  );
}

class ProjectsPage extends StatefulWidget { const ProjectsPage({super.key}); @override State<ProjectsPage> createState()=>_ProjectsPageState(); }
class _ProjectsPageState extends State<ProjectsPage> {
  List<Map<String,dynamic>> items=[]; bool loading=true;
  @override void initState(){super.initState();_load();}
  Future<void> _load() async {final p=await SharedPreferences.getInstance();try{final raw=p.getString('creative_projects_v1');items=raw==null?[]:(jsonDecode(raw) as List).whereType<Map>().map((e)=>Map<String,dynamic>.from(e)).toList();}catch(_){items=[];}if(mounted)setState(()=>loading=false);}
  Future<void> _delete(String id) async {items.removeWhere((e)=>e['id']==id);final p=await SharedPreferences.getInstance();await p.setString('creative_projects_v1',jsonEncode(items));if(mounted)setState(()=>{});}
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(18),children:[const _PageHeading('My Projects','Your saved scripts and storyboards stay on this device.'),const SizedBox(height:16),
    if(loading) const Center(child:CircularProgressIndicator()) else if(items.isEmpty) _Panel(child:Column(children:[const Icon(Icons.video_library_outlined,size:48,color:_purple),const SizedBox(height:10),const Text('No saved projects yet',style:TextStyle(fontWeight:FontWeight.bold)),const SizedBox(height:6),const Text('Open AI Create, prepare a storyboard and save it here.',textAlign:TextAlign.center,style:TextStyle(color:_muted))]))
    else ...items.map((p)=>Padding(padding:const EdgeInsets.only(bottom:10),child:_Panel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[const Icon(Icons.movie_creation_outlined,color:_purple),const SizedBox(width:8),Expanded(child:Text(p['title']??'Untitled',style:const TextStyle(fontWeight:FontWeight.bold))),IconButton(onPressed:()=>_delete(p['id']??''),icon:const Icon(Icons.delete_outline))]),Text('${p['format']} • ${p['duration']} • ${p['quality']}',style:const TextStyle(color:_muted,fontSize:11)),const SizedBox(height:6),Text(p['prompt']??''),ExpansionTile(tilePadding:EdgeInsets.zero,title:const Text('View script and storyboard'),children:[Text(p['script']??''),...(p['scenes'] as List? ?? const []).map((s)=>ListTile(title:Text(s['title']??'Scene'),subtitle:Text(s['visual']??'')))])])))),
    const Text('Cloud sync, team sharing and generated video files require backend storage and account services.',style:TextStyle(color:_muted,fontSize:11)),
  ]);
}

class AudioPage extends StatefulWidget {
  const AudioPage({super.key});
  @override
  State<AudioPage> createState() => _AudioPageState();
}

class _AudioPageState extends State<AudioPage> {
  static const _tracksKey = 'audio_library_tracks';
  static const _musicVolumeKey = 'audio_music_volume';
  static const _voiceVolumeKey = 'audio_voice_volume';
  static const _fadeInKey = 'audio_fade_in_seconds';
  static const _fadeOutKey = 'audio_fade_out_seconds';

  List<String> tracks = [];
  double musicVolume = 0.8;
  double voiceVolume = 1.0;
  double fadeIn = 1.0;
  double fadeOut = 1.0;
  bool loading = true;
  final AudioPlayer audioPlayer = AudioPlayer();
  String? activeTrack;
  bool audioPlaying = false;
  final AudioRecorder voiceRecorder = AudioRecorder();
  bool isRecordingVoice = false;
  String? recordedVoicePath;
  bool videoAudioEnabled = true;
  bool musicTrackEnabled = true;
  bool voiceRecordingEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadAudioSettings();
    audioPlayer.playerStateStream.listen((state) {
      if (!mounted) return;
      setState(() => audioPlaying = state.playing);
    });
  }

  @override
  void dispose() {
    audioPlayer.dispose();
    voiceRecorder.dispose();
    super.dispose();
  }

  Future<void> _loadAudioSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      tracks = prefs.getStringList(_tracksKey) ?? [];
      musicVolume = prefs.getDouble(_musicVolumeKey) ?? 0.8;
      voiceVolume = prefs.getDouble(_voiceVolumeKey) ?? 1.0;
      fadeIn = prefs.getDouble(_fadeInKey) ?? 1.0;
      fadeOut = prefs.getDouble(_fadeOutKey) ?? 1.0;
      recordedVoicePath = prefs.getString('audio_recorded_voice_path');
      videoAudioEnabled = prefs.getBool('audio_lane_video_enabled') ?? true;
      musicTrackEnabled = prefs.getBool('audio_lane_music_enabled') ?? true;
      voiceRecordingEnabled = prefs.getBool('audio_lane_voice_enabled') ?? true;
      loading = false;
    });
    await audioPlayer.setVolume(musicVolume);
  }

  Future<void> _saveAudioSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_tracksKey, tracks);
    await prefs.setDouble(_musicVolumeKey, musicVolume);
    await prefs.setDouble(_voiceVolumeKey, voiceVolume);
    await prefs.setDouble(_fadeInKey, fadeIn);
    await prefs.setDouble(_fadeOutKey, fadeOut);
    await prefs.setBool('audio_lane_video_enabled', videoAudioEnabled);
    await prefs.setBool('audio_lane_music_enabled', musicTrackEnabled);
    await prefs.setBool('audio_lane_voice_enabled', voiceRecordingEnabled);
  }

  Future<void> _startVoiceRecording() async {
    try {
      if (!await voiceRecorder.hasPermission()) {
        if (mounted) _message(context, 'Microphone permission is required to record voice.');
        return;
      }
      final directory = await getApplicationDocumentsDirectory();
      final path = '${directory.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
      await voiceRecorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 128000, sampleRate: 44100),
        path: path,
      );
      if (mounted) setState(() => isRecordingVoice = true);
    } catch (e) {
      if (mounted) _message(context, 'Could not start voice recording: $e');
    }
  }

  Future<void> _stopVoiceRecording() async {
    try {
      final path = await voiceRecorder.stop();
      if (path == null || path.isEmpty) {
        if (mounted) _message(context, 'No recording file was created.');
        return;
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('audio_recorded_voice_path', path);
      if (!mounted) return;
      setState(() {
        isRecordingVoice = false;
        recordedVoicePath = path;
      });
      _message(context, 'Voice recording saved on this device.');
    } catch (e) {
      if (mounted) _message(context, 'Could not save voice recording: $e');
    }
  }

  Future<void> _playRecordedVoice() async {
    final path = recordedVoicePath;
    if (path == null) return;
    try {
      await audioPlayer.setFilePath(path);
      await audioPlayer.setVolume(voiceVolume);
      await audioPlayer.play();
      if (mounted) setState(() => activeTrack = null);
    } catch (e) {
      if (mounted) _message(context, 'Could not play the saved voice recording.');
    }
  }

  Future<void> _deleteRecordedVoice() async {
    final path = recordedVoicePath;
    if (path == null) return;
    await audioPlayer.stop();
    try {
      await voice_files.deleteVoiceFile(path);
    } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('audio_recorded_voice_path');
    if (mounted) setState(() {
      recordedVoicePath = null;
      isRecordingVoice = false;
      audioPlaying = false;
    });
  }

  Future<void> _importAudio() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
        allowMultiple: true,
        withData: false,
      );
      if (result == null || result.files.isEmpty) return;
      final selected = result.files
          .map((file) => file.path)
          .whereType<String>()
          .where((path) => path.isNotEmpty)
          .toList();
      if (selected.isEmpty) {
        if (mounted) _message(context, 'Could not access the selected audio file on this device.');
        return;
      }
      setState(() {
        for (final path in selected) {
          if (!tracks.contains(path)) tracks.add(path);
        }
      });
      await _saveAudioSettings();
      if (mounted) _message(context, '${selected.length} audio file(s) added to your local library.');
    } catch (e) {
      if (mounted) _message(context, 'Audio import failed: $e');
    }
  }

  Future<void> _toggleTrack(String path) async {
    try {
      if (activeTrack == path && audioPlaying) {
        await audioPlayer.pause();
        return;
      }
      if (activeTrack != path) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('audio_selected_music_track', path);
        await audioPlayer.setFilePath(path);
        await audioPlayer.setVolume(musicVolume);
        if (!mounted) return;
        setState(() => activeTrack = path);
      }
      await audioPlayer.play();
    } catch (e) {
      if (mounted) _message(context, 'Could not play this audio file. Check that the file is still available.');
    }
  }

  Future<void> _removeTrack(String path) async {
    if (activeTrack == path) {
      await audioPlayer.stop();
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('audio_selected_music_track');
      if (mounted) setState(() { activeTrack = null; audioPlaying = false; });
    }
    if (!mounted) return;
    setState(() => tracks.remove(path));
    await _saveAudioSettings();
  }

  String _fileName(String path) => path.split(RegExp(r'[/\\\\]')).last;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(18),
    children: [
      const _PageHeading('Audio Studio', 'Build a local library and prepare your sound mix.'),
      const SizedBox(height: 18),
      _Panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Expanded(child: Text('My audio library', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold))),
          FilledButton.icon(onPressed: _importAudio, icon: const Icon(Icons.add), label: const Text('Import')),
        ]),
        const SizedBox(height: 8),
        const Text('Import audio files from your phone. Files stay on this device; importing does not yet mix them into a video.', style: TextStyle(color: _muted, fontSize: 12)),
        const SizedBox(height: 12),
        if (loading)
          const Center(child: Padding(padding: EdgeInsets.all(18), child: CircularProgressIndicator()))
        else if (tracks.isEmpty)
          const ListTile(leading: Icon(Icons.library_music_outlined, color: _purple), title: Text('No audio files yet'), subtitle: Text('Add MP3, M4A, WAV or another supported audio file.'))
        else
          ...tracks.map((path) => ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(backgroundColor: _panel, child: Icon(Icons.music_note, color: _purple)),
            title: Text(_fileName(path), maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(path, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: _muted)),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(tooltip: activeTrack == path && audioPlaying ? 'Pause preview' : 'Play preview', onPressed: () => _toggleTrack(path), icon: Icon(activeTrack == path && audioPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill, color: _purple)),
              IconButton(tooltip: 'Remove from library', onPressed: () => _removeTrack(path), icon: const Icon(Icons.delete_outline)),
            ]),
          )),
      ])),
      if (activeTrack != null)
        _Panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Selected for video export', style: TextStyle(color: _purple, fontWeight: FontWeight.bold, fontSize: 12)),
          const Text('The track you preview here will be used as looping background music when you export from Video Editor.', style: TextStyle(color: _muted, fontSize: 11)),
          const SizedBox(height: 8),
          const Text('Now playing', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(_fileName(activeTrack!), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _muted, fontSize: 12)),
          StreamBuilder<Duration>(
            stream: audioPlayer.positionStream,
            builder: (context, positionSnapshot) {
              final position = positionSnapshot.data ?? Duration.zero;
              return StreamBuilder<Duration?>(
                stream: audioPlayer.durationStream,
                builder: (context, durationSnapshot) {
                  final duration = durationSnapshot.data ?? Duration.zero;
                  final maxMs = duration.inMilliseconds > 0 ? duration.inMilliseconds : 1;
                  final value = position.inMilliseconds.clamp(0, maxMs).toDouble();
                  String label(Duration d) => '${d.inMinutes.remainder(60).toString().padLeft(2, '0')}:${d.inSeconds.remainder(60).toString().padLeft(2, '0')}';
                  return Column(children: [
                    Slider(
                      min: 0, max: maxMs.toDouble(), value: value,
                      onChanged: duration == Duration.zero ? null : (v) => audioPlayer.seek(Duration(milliseconds: v.round())),
                    ),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text(label(position), style: const TextStyle(color: _muted, fontSize: 11)),
                      Text(label(duration), style: const TextStyle(color: _muted, fontSize: 11)),
                    ]),
                  ]);
                },
              );
            },
          ),
          Row(children: [
            IconButton.filledTonal(onPressed: audioPlaying ? () => audioPlayer.pause() : () => audioPlayer.play(), icon: Icon(audioPlaying ? Icons.pause : Icons.play_arrow)),
            const SizedBox(width: 8),
            OutlinedButton.icon(onPressed: () async { await audioPlayer.stop(); if (mounted) setState(() { activeTrack = null; audioPlaying = false; }); }, icon: const Icon(Icons.stop), label: const Text('Stop')),
          ]),
        ])),
      const SizedBox(height: 16),
      _Panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Multitrack Audio Timeline', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        const Text('Manage your audio lanes independently. Lane settings are saved on this device.', style: TextStyle(color: _muted, fontSize: 12)),
        const SizedBox(height: 12),
        _AudioLaneTile(
          icon: Icons.movie_outlined,
          title: 'Track 1 · Original video audio',
          subtitle: 'Sound captured in your imported video',
          enabled: videoAudioEnabled,
          onChanged: (v) { setState(() => videoAudioEnabled = v); _saveAudioSettings(); },
        ),
        const Divider(height: 18),
        _AudioLaneTile(
          icon: Icons.music_note,
          title: 'Track 2 · Background music',
          subtitle: activeTrack == null ? 'No music selected' : _fileName(activeTrack!),
          enabled: musicTrackEnabled,
          onChanged: (v) { setState(() => musicTrackEnabled = v); _saveAudioSettings(); },
        ),
        const Divider(height: 18),
        _AudioLaneTile(
          icon: Icons.mic_none,
          title: 'Track 3 · Voice recording',
          subtitle: recordedVoicePath == null ? 'No narration recorded' : _fileName(recordedVoicePath!),
          enabled: voiceRecordingEnabled,
          onChanged: (v) { setState(() => voiceRecordingEnabled = v); _saveAudioSettings(); },
        ),
        const SizedBox(height: 8),
        const Text('Original video audio and background music switches affect video export. Voice recording is saved and previewable; placing it on the rendered timeline is still being developed.', style: TextStyle(color: _muted, fontSize: 11)),
      ])),
      const SizedBox(height: 16),
      _Panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Mix preparation', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        const Text('Save preferred levels and fade durations for the next mixing stage.', style: TextStyle(color: _muted, fontSize: 12)),
        const SizedBox(height: 16),
        Text('Music volume · ${(musicVolume * 100).round()}%'),
        Slider(value: musicVolume, onChanged: (v) { setState(() => musicVolume = v); audioPlayer.setVolume(v); }, onChangeEnd: (_) => _saveAudioSettings()),
        Text('Voice volume · ${(voiceVolume * 100).round()}%'),
        Slider(value: voiceVolume, onChanged: (v) => setState(() => voiceVolume = v), onChangeEnd: (_) => _saveAudioSettings()),
        const Text('Voice level is saved as a mix preference; voice-track playback is not connected yet.', style: TextStyle(color: _muted, fontSize: 11)),
        Text('Fade in · ${fadeIn.toStringAsFixed(1)} sec'),
        Slider(min: 0, max: 5, divisions: 10, value: fadeIn, onChanged: (v) => setState(() => fadeIn = v), onChangeEnd: (_) => _saveAudioSettings()),
        Text('Fade out · ${fadeOut.toStringAsFixed(1)} sec'),
        Slider(min: 0, max: 5, divisions: 10, value: fadeOut, onChanged: (v) => setState(() => fadeOut = v), onChangeEnd: (_) => _saveAudioSettings()),
      ])),
      const SizedBox(height: 14),
      _Panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Voice Recording Studio', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 5),
        const Text('Record a narration with your phone microphone and save it locally.', style: TextStyle(color: _muted, fontSize: 12)),
        const SizedBox(height: 12),
        if (isRecordingVoice)
          FilledButton.icon(onPressed: _stopVoiceRecording, icon: const Icon(Icons.stop_circle_outlined), label: const Text('Stop and save recording'))
        else
          FilledButton.icon(onPressed: _startVoiceRecording, icon: const Icon(Icons.mic), label: const Text('Start voice recording')),
        if (isRecordingVoice)
          const Padding(padding: EdgeInsets.only(top: 8), child: Row(children: [Icon(Icons.fiber_manual_record, color: Colors.red, size: 14), SizedBox(width: 6), Text('Recording…', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold))])),
        if (recordedVoicePath != null) ...[
          const Divider(height: 24),
          const Text('Saved narration', style: TextStyle(fontWeight: FontWeight.bold)),
          Text(_fileName(recordedVoicePath!), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _muted, fontSize: 12)),
          Row(children: [
            IconButton(tooltip: 'Play saved voice', onPressed: _playRecordedVoice, icon: const Icon(Icons.play_circle_fill, color: _purple)),
            IconButton(tooltip: 'Delete recording', onPressed: _deleteRecordedVoice, icon: const Icon(Icons.delete_outline)),
          ]),
          const Text('Recording is saved on this phone. Adding it as a separate timeline layer is a later step.', style: TextStyle(color: _muted, fontSize: 11)),
        ],
      ])),

      const _ToolCard(icon: Icons.subtitles_rounded, title: 'Captions', detail: 'Timed subtitle editing and automatic transcription are still in development.', tag: 'PLANNED'),
    ],
  );
}

class _AudioLaneTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool enabled;
  final ValueChanged<bool> onChanged;
  const _AudioLaneTile({required this.icon, required this.title, required this.subtitle, required this.enabled, required this.onChanged});
  @override
  Widget build(BuildContext context) => Row(children: [
    Icon(icon, color: _purple),
    const SizedBox(width: 10),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
      Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _muted, fontSize: 11)),
    ])),
    Switch(value: enabled, onChanged: onChanged),
  ]);
}

class SettingsPage extends StatelessWidget {
  final ThemeMode mode;
  final ValueChanged<ThemeMode> onChanged;
  const SettingsPage({super.key, required this.mode, required this.onChanged});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    const _PageHeading('Settings', 'Make the studio feel like yours.'),
    const SizedBox(height: 18),
    _Panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Appearance', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
      const SizedBox(height: 6),
      const Text('Choose your preferred app theme.', style: TextStyle(color: _muted)),
      const SizedBox(height: 12),
      RadioListTile<ThemeMode>(contentPadding: EdgeInsets.zero, value: ThemeMode.dark, groupValue: mode, onChanged: (v) => onChanged(v!), title: const Text('Dark theme')),
      RadioListTile<ThemeMode>(contentPadding: EdgeInsets.zero, value: ThemeMode.light, groupValue: mode, onChanged: (v) => onChanged(v!), title: const Text('Light theme')),
      RadioListTile<ThemeMode>(contentPadding: EdgeInsets.zero, value: ThemeMode.system, groupValue: mode, onChanged: (v) => onChanged(v!), title: const Text('Use device setting')),
    ])),
    const SizedBox(height: 14),
    const _ToolCard(icon: Icons.shield_outlined, title: 'Privacy and security', detail: 'Secure sign-in, protected media and safe API storage.', tag: 'SECURITY'),
    const _ToolCard(icon: Icons.info_outline, title: 'About KUMAR EDIT', detail: 'AI VIDEO STUDIO • CREATE • EDIT • PRODUCE • PUBLISH', tag: 'VERSION 1.0'),
  ]);
}

class _Panel extends StatelessWidget {
  final Widget child;
  const _Panel({required this.child});
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(20), border: Border.all(color: Theme.of(context).dividerColor.withValues(alpha: .35))), child: child);
}
class _PageHeading extends StatelessWidget {
  final String title, subtitle;
  const _PageHeading(this.title, this.subtitle);
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w900)), const SizedBox(height: 5), Text(subtitle, style: const TextStyle(color: _muted))]);
}
class _SectionTitle extends StatelessWidget {
  final String title, subtitle;
  const _SectionTitle(this.title, this.subtitle);
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)), const SizedBox(height: 3), Text(subtitle, style: const TextStyle(color: _muted, fontSize: 12))]);
}
class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 7), child: Text(text, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.3, color: _muted)));
}
class _ToolCard extends StatelessWidget {
  final IconData icon;
  final String title, detail, tag;
  const _ToolCard({required this.icon, required this.title, required this.detail, required this.tag});
  @override
  Widget build(BuildContext context) => Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(18), border: Border.all(color: Theme.of(context).dividerColor.withValues(alpha: .3))), child: Row(children: [Container(width: 46, height: 46, decoration: BoxDecoration(color: _purple.withValues(alpha: .14), borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: _purple)), const SizedBox(width: 13), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.bold)), const SizedBox(height: 3), Text(detail, style: const TextStyle(color: _muted, fontSize: 12))])), const SizedBox(width: 8), Text(tag, style: const TextStyle(color: _purple, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: .7))]));
}
class _StepTile extends StatelessWidget {
  final String number, title, detail;
  const _StepTile({required this.number, required this.title, required this.detail});
  @override
  Widget build(BuildContext context) => ListTile(contentPadding: const EdgeInsets.symmetric(vertical: 2), leading: CircleAvatar(backgroundColor: _purple.withValues(alpha: .15), child: Text(number, style: const TextStyle(color: _purple, fontWeight: FontWeight.bold, fontSize: 11))), title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(detail, style: const TextStyle(color: _muted, fontSize: 12)));
}
class _ChipLabel extends StatelessWidget {
  final String text;
  const _ChipLabel(this.text);
  @override
  Widget build(BuildContext context) => Chip(label: Text(text), side: BorderSide(color: _purple.withValues(alpha: .25)), backgroundColor: _purple.withValues(alpha: .08));
}
void _message(BuildContext context, String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
