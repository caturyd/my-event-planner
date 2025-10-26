import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

void main() {
  runApp(MyEventPlannerApp());
}

class MyEventPlannerApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Event Planner',
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: EventHomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class EventHomePage extends StatefulWidget {
  @override
  State<EventHomePage> createState() => _EventHomePageState();
}

class _EventHomePageState extends State<EventHomePage>
    with SingleTickerProviderStateMixin {
  final List<Map<String, dynamic>> _events = [];
  late TabController _tabController;

  final _titleController = TextEditingController();
  String _selectedCategory = 'Seminar';
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  File? _image;
  VideoPlayerController? _videoController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  // Tambah event
  void _addEvent() {
    if (_titleController.text.isEmpty ||
        _selectedDate == null ||
        _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lengkapi semua data event!')),
      );
      return;
    }

    setState(() {
      _events.add({
        'title': _titleController.text,
        'category': _selectedCategory,
        'date': _selectedDate,
        'time': _selectedTime,
      });
    });

    _titleController.clear();
    _selectedDate = null;
    _selectedTime = null;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Event berhasil disimpan!')),
    );
  }

  // Pilih tanggal
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  // Pilih waktu
  Future<void> _pickTime() async {
    final picked =
        await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (picked != null) setState(() => _selectedTime = picked);
  }

  // Ambil foto
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  // Pilih video promosi (dari file lokal)
  Future<void> _pickVideo() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickVideo(source: ImageSource.gallery);
    if (pickedFile != null) {
      _videoController?.dispose();
      _videoController = VideoPlayerController.file(File(pickedFile.path))
        ..initialize().then((_) {
          setState(() {});
          _videoController!.play();
        });
    }
  }

  // Hapus event
  void _deleteEvent(int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Hapus Event'),
        content: Text('Apakah kamu yakin ingin menghapus event ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Batal')),
          TextButton(
            onPressed: () {
              setState(() {
                _events.removeAt(index);
              });
              Navigator.pop(context);
            },
            child: Text('Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text('My Event Planner'),
          bottom: TabBar(
            controller: _tabController,
            tabs: const [
              Tab(icon: Icon(Icons.list), text: 'Daftar Event'),
              Tab(icon: Icon(Icons.add), text: 'Tambah Event'),
              Tab(icon: Icon(Icons.video_library), text: 'Media'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            // ===== TAB 1: DAFTAR EVENT =====
            ListView.builder(
              itemCount: _events.length,
              itemBuilder: (context, index) {
                final e = _events[index];
                return AnimatedSwitcher(
                  duration: Duration(milliseconds: 300),
                  child: Card(
                    key: ValueKey(e),
                    margin: EdgeInsets.all(8),
                    child: ListTile(
                      title: Text(e['title']),
                      subtitle: Text(
                        '${e['category']} - '
                        '${e['date'].toString().split(" ")[0]} '
                        '(${e['time'].format(context)})',
                      ),
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'hapus') _deleteEvent(index);
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: 'hapus',
                            child: Text('Hapus'),
                          ),
                        ],
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DetailEventPage(event: e),
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),

            // ===== TAB 2: TAMBAH EVENT =====
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ListView(
                children: [
                  TextField(
                    controller: _titleController,
                    decoration: InputDecoration(
                      labelText: 'Judul Acara',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _selectedCategory,
                    items: ['Seminar', 'Ulang Tahun', 'Kegiatan Kampus']
                        .map((cat) =>
                            DropdownMenuItem(value: cat, child: Text(cat)))
                        .toList(),
                    onChanged: (val) => setState(() {
                      _selectedCategory = val!;
                    }),
                    decoration: InputDecoration(
                      labelText: 'Kategori',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          icon: Icon(Icons.date_range),
                          label: Text(_selectedDate == null
                              ? 'Pilih Tanggal'
                              : _selectedDate.toString().split(' ')[0]),
                          onPressed: _pickDate,
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          icon: Icon(Icons.access_time),
                          label: Text(_selectedTime == null
                              ? 'Pilih Waktu'
                              : _selectedTime!.format(context)),
                          onPressed: _pickTime,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  ElevatedButton.icon(
                    icon: Icon(Icons.save),
                    label: Text('Simpan Event'),
                    onPressed: _addEvent,
                  ),
                ],
              ),
            ),

            // ===== TAB 3: MEDIA (FOTO & VIDEO) =====
            SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('📸 Foto Acara', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    SizedBox(height: 10),
                    _image == null
                        ? Text('Belum ada foto diambil')
                        : Image.file(_image!, width: 250, height: 250),
                    SizedBox(height: 10),
                    ElevatedButton.icon(
                      icon: Icon(Icons.camera_alt),
                      label: Text('Ambil Foto'),
                      onPressed: _pickImage,
                    ),
                    Divider(height: 40, thickness: 1.2),
                    Text('🎬 Video Promosi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    SizedBox(height: 10),
                    _videoController == null
                        ? Text('Belum ada video dipilih')
                        : AspectRatio(
                            aspectRatio: _videoController!.value.aspectRatio,
                            child: VideoPlayer(_videoController!),
                          ),
                    SizedBox(height: 10),
                    ElevatedButton.icon(
                      icon: Icon(Icons.video_library),
                      label: Text('Pilih Video Promosi'),
                      onPressed: _pickVideo,
                    ),
                    if (_videoController != null)
                      ElevatedButton.icon(
                        icon: Icon(_videoController!.value.isPlaying
                            ? Icons.pause
                            : Icons.play_arrow),
                        label: Text(_videoController!.value.isPlaying
                            ? 'Pause Video'
                            : 'Play Video'),
                        onPressed: () {
                          setState(() {
                            _videoController!.value.isPlaying
                                ? _videoController!.pause()
                                : _videoController!.play();
                          });
                        },
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===== HALAMAN DETAIL EVENT =====
class DetailEventPage extends StatelessWidget {
  final Map<String, dynamic> event;

  const DetailEventPage({required this.event, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Detail Event')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              event['title'],
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text('Kategori: ${event['category']}'),
            SizedBox(height: 8),
            Text('Tanggal: ${event['date'].toString().split(" ")[0]}'),
            SizedBox(height: 8),
            Text('Waktu: ${event['time'].format(context)}'),
            SizedBox(height: 24),
            Center(
              child: ElevatedButton.icon(
                icon: Icon(Icons.arrow_back),
                label: Text('Kembali'),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
