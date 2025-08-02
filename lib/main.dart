import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

// The main entry point for the Flutter application.
void main() {
  runApp(const MyApp());
}

// The root widget of the application.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cassette Player',
      theme: ThemeData.dark(),
      debugShowCheckedModeBanner: false,
      home: const CassettePlayerScreen(),
    );
  }
}

// The main screen of the app, which holds the state for the player and animation.
class CassettePlayerScreen extends StatefulWidget {
  const CassettePlayerScreen({super.key});

  @override
  State<CassettePlayerScreen> createState() => _CassettePlayerScreenState();
}

class _CassettePlayerScreenState extends State<CassettePlayerScreen>
    with SingleTickerProviderStateMixin {
  // Player for handling audio streaming.
  final AudioPlayer _player = AudioPlayer();
  // Controller for the reel rotation animation.
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    // Initialize the animation controller.
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500), // Speed of one full rotation.
    );

    // Set up the audio player and its listeners.
    _setupAudioPlayer();
  }

  void _setupAudioPlayer() async {
    // Listen to the player's playing state to control the reel animation.
    _player.playingStream.listen((isPlaying) {
      if (isPlaying) {
        _animationController.repeat(); // Start spinning the reels.
      } else {
        _animationController.stop(); // Stop spinning the reels.
      }
    });

    try {
      // Set the audio source URL. This is a test radio stream.
      // You can replace this with your own MP3 stream URL.
      await _player.setUrl("https://icecast.vrt.be/stubru-high.mp3");
    } catch (e) {
      // Handle potential errors like no internet connection.
      print("Error loading audio source: $e");
    }
  }

  // Release resources when the widget is removed from the widget tree.
  @override
  void dispose() {
    _animationController.dispose(); // Dispose animation controller.
    _player.dispose(); // Dispose audio player.
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Retro Music Streamer'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildCassette(),
            const SizedBox(height: 50),
            _buildControls(),
          ],
        ),
      ),
    );
  }

  // Builds the cassette widget with the spinning reels.
  Widget _buildCassette() {
    return Stack(
      alignment: Alignment.center,
      children: [
        // The static body of the cassette.
        Image.asset('assets/images/cassette_body.png'),
        // The left reel, wrapped in a RotationTransition.
        Positioned(
          left: 80, // Approximate position.
          top: 60,
          child: RotationTransition(
            turns: _animationController,
            child: Image.asset('assets/images/cassette_reel.png', width: 60),
          ),
        ),
        // The right reel, wrapped in a RotationTransition.
        Positioned(
          right: 80, // Approximate position.
          top: 60,
          child: RotationTransition(
            turns: _animationController,
            child: Image.asset('assets/images/cassette_reel.png', width: 60),
          ),
        ),
      ],
    );
  }

  // Builds the player controls (play/pause/loading).
  Widget _buildControls() {
    return StreamBuilder<PlayerState>(
      stream: _player.playerStateStream,
      builder: (context, snapshot) {
        final playerState = snapshot.data;
        final processingState = playerState?.processingState;
        final playing = playerState?.playing;

        // Show a loading indicator while buffering or loading.
        if (processingState == ProcessingState.loading ||
            processingState == ProcessingState.buffering) {
          return const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          );
        }
        // If not playing, show the play button.
        else if (playing != true) {
          return IconButton(
            icon: const Icon(Icons.play_circle_filled),
            iconSize: 80.0,
            color: Colors.white,
            onPressed: _player.play,
          );
        }
        // If playing, show the pause button.
        else if (processingState != ProcessingState.completed) {
          return IconButton(
            icon: const Icon(Icons.pause_circle_filled),
            iconSize: 80.0,
            color: Colors.white,
            onPressed: _player.pause,
          );
        }
        // If completed, show a replay button (for non-live streams).
        else {
          return IconButton(
            icon: const Icon(Icons.replay_circle_filled),
            iconSize: 80.0,
            color: Colors.white,
            onPressed: () => _player.seek(Duration.zero),
          );
        }
      },
    );
  }
}
