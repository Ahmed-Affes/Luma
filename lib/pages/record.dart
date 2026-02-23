import 'dart:typed_data';
import 'package:avatar_glow/avatar_glow.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloudflare_ai/cloudflare_ai.dart';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:luma/service/local_notification_service.dart';

class DreamRecord extends StatefulWidget {
  const DreamRecord({super.key});

  @override
  State<DreamRecord> createState() => _DreamRecordState();
}

class _DreamRecordState extends State<DreamRecord> {
  final stt.SpeechToText speechToText = stt.SpeechToText();
  final TextEditingController dreamController = TextEditingController();

  late final TextToImageModel imageModel;
  late final TextGenerationModel textModel;

  final cloudinary = CloudinaryPublic(
    'dipkdtz3c',
    'Luma_dream_uploads',
    cache: false,
  );

  static const imageAccountId = String.fromEnvironment('CF_IMAGE_ACCOUNT_ID', defaultValue: '');
  static const imageToken = String.fromEnvironment('CF_IMAGE_TOKEN', defaultValue: '');
  static const textAccountId = String.fromEnvironment('CF_TEXT_ACCOUNT_ID', defaultValue: '');
  static const textToken = String.fromEnvironment('CF_TEXT_TOKEN', defaultValue: '');

  bool _speechEnabled = false;
  bool loading = false;
  bool generationSuccess = false;
  Uint8List? dreamImage;
  String? dreamText;
  String? errorMessage;
  String? title;
  String? selectedMood;
  bool share = false;

  final List<String> moodOptions = [
    'Peaceful',
    'Mystical',
    'Intense',
    'Romantic',
    'Nightmare',
    'Surreal',
    'Emotional',
    'Adventurous',
    'Spiritual',
    'Funny'
  ];

  @override
  void initState() {
    super.initState();
    _initSpeech();

    imageModel = TextToImageModel(
      accountId: imageAccountId,
      apiKey: imageToken,
      model: TextToImageModels.STABLE_DIFFUSION_XL_LIGHTNING,
    );

    textModel = TextGenerationModel(
      accountId: textAccountId,
      apiKey: textToken,
      model: TextGenerationModels.GEMMA_7B_IT,
    );
  }

  void _initSpeech() async {
    _speechEnabled = await speechToText.initialize();
    setState(() {});
  }

  void _startListening() async {
    dreamController.clear();
    errorMessage = null;
    setState(() {});

    await speechToText.listen(
      onResult: _onSpeechResult,
      listenFor: const Duration(minutes: 10),
      pauseFor: const Duration(seconds: 30),
      partialResults: true,
      listenMode: stt.ListenMode.dictation,
    );
    setState(() {});
  }

  void _stopListening() async {
    await speechToText.stop();
    setState(() {});
  }

  void _onSpeechResult(SpeechRecognitionResult result) {
    setState(() {
      dreamController.text = result.recognizedWords;
      dreamController.selection = TextSelection.fromPosition(
        TextPosition(offset: dreamController.text.length),
      );
    });
  }

  Future<void> titlemood() async {
    if (dreamText == null) return;
    if (dreamController.text.trim().isEmpty) return;

    final suggestPrompt = """
You are a dream interpreter.

Dream description: "${dreamController.text.trim()}"
Positive interpretation: "$dreamText"

CRITICAL RULES FOR MOOD SELECTION (APPLY IN THIS ORDER):

1. If dream contains ANY: fear, terror, scary, horror, chased, monster, demon, violence, death, danger, panic, attack → MOOD = NIGHTMARE

2. If dream contains ANY: kiss, romance, love, passion, date, intimate, boyfriend, girlfriend, cuddle, affection → MOOD = ROMANTIC

3. If dream contains ANY: weird, bizarre, strange, impossible, floating, time travel, backward time, alternate reality, colors as speech, underwater sky, surreal, dream logic → MOOD = SURREAL

4. If dream contains ANY: magic, wizard, witch, spell, supernatural, ghost, spirit, angel, god, mystical → MOOD = MYSTICAL

5. If dream contains ANY: journey, travel, explore, quest, discovery, adventure, treasure, climb, sail, fly → MOOD = ADVENTUROUS

6. If dream contains ANY: joke, laugh, hilarious, silly, absurd, comedy, funny → MOOD = FUNNY

7. If dream contains ANY: enlightenment, awakening, higher power, prayer, meditation, soul, afterlife, destiny → MOOD = SPIRITUAL

8. If dream contains ANY: calm, serene, relaxing, peace, quiet, nature, happy, joy, harmony → MOOD = PEACEFUL

9. If dream contains ANY: cry, sadness, anger, jealousy, nostalgia, grief, heartbreak, emotional → MOOD = EMOTIONAL

10. If dream contains ANY: stress, pressure, competition, argument, conflict, tension, excitement → MOOD = INTENSE

USE FIRST MATCHING RULE. CHECK DREAM DESCRIPTION ONLY (ignore positive interpretation).

Now suggest:
1. Very short poetic title (4-6 words maximum)
2. Choose ONLY ONE best mood from: Peaceful, Mystical, Intense, Romantic, Nightmare, Surreal, Emotional, Adventurous, Spiritual, Funny

Answer in this exact format and nothing else:

TITLE: Your title here
MOOD: One mood from the list
""";

    try {
      final res = await textModel.generateText(suggestPrompt);
      if (res.success) {
        if (res.result != null) {
          if (res.result!.response != null) {
            final answer = res.result!.response!.trim();

            final titleMatch = RegExp(r'TITLE:\s*(.+)').firstMatch(answer);
            final moodMatch = RegExp(r'MOOD:\s*(.+)').firstMatch(answer);

            setState(() {
              if (titleMatch != null) {
                title = titleMatch.group(1)!.trim();
              }
              if (moodMatch != null) {
                final mood = moodMatch.group(1)!.trim();
                if (moodOptions.contains(mood)) {
                  selectedMood = mood;
                }
              }
            });
          }
        }
      }
    } catch (_) {}
  }

  void generateDream() async {
    String dream = dreamController.text.trim();
    if (dream.isEmpty) {
      setState(() {
        errorMessage = "Please record or write your dream first";
      });
      return;
    }

    setState(() {
      loading = true;
      errorMessage = null;
      dreamImage = null;
      dreamText = null;
      generationSuccess = false;
      title = null;
      selectedMood = null;
    });

    String imagePrompt = "An artistic illustration of $dream, colorful, dreamy, soft lighting";

    Uint8List? imageBytes;
    String? generatedText;

    try {
      imageBytes = await imageModel.generateImage(imagePrompt);
      final textRes = await textModel.generateText(
        "Explain the true meaning of this dream in clear and simple English. Be honest and balanced — the meaning can be positive, neutral, or negative depending on the dream. Mention the main feeling or mood of the dream (for example: Peaceful, Mystical, Intense, Romantic, Nightmare, Surreal, Emotional, Adventurous, Spiritual, Funny) and why it fits. Do not exaggerate, sugar-coat, or add unrelated details. Keep it easy to understand: \"$dream\"",
      );
      if (textRes.success) {
        if (textRes.result != null) {
          if (textRes.result!.response != null) {
            generatedText = textRes.result!.response!.trim();
          }
        }
      }
    } catch (_) {}

    if (!mounted) return;

    setState(() {
      loading = false;

      if (imageBytes != null) {
        if (generatedText != null) {
          dreamImage = imageBytes;
          dreamText = generatedText;
          generationSuccess = true;
          titlemood();
          LocalNotificationService.showDreamReadyNotification();
        } else {
          errorMessage = "Generation failed. Try again!";
        }
      } else {
        errorMessage = "Generation failed. Try again!";
      }
    });
  }

  Future<void> saveDream() async {
    if (dreamImage == null || dreamText == null) return;

    setState(() {
      loading = true;
      errorMessage = null;
    });

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() {
        loading = false;
        errorMessage = "You must be signed in to save";
      });
      return;
    }
    final uid = user.uid;
    try {
      final response = await cloudinary.uploadFile(
        CloudinaryFile.fromBytesData(
          dreamImage!,
          identifier: 'dream_${DateTime.now().millisecondsSinceEpoch}.jpg',
          folder: 'dreams/$uid',
          resourceType: CloudinaryResourceType.Image,
        ),
      );
      final imageUrl = response.secureUrl;
      final db = FirebaseFirestore.instance;
      db
          .collection('users')
          .doc(uid)
          .collection('dreams')
          .add({
        'originalDream': dreamController.text.trim(),
        'generatedText': dreamText,
        'imageUrl': imageUrl,
        'title': title,
        'mood': selectedMood,
        'timestamp': FieldValue.serverTimestamp(),
        'isShare': share,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              share ? "Dream saved & shared! 🌟" : "Dream saved successfully! 🌙"
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = "Save failed";
        });
      }
    }

    if (mounted) {
      setState(() {
        loading = false;
      });
    }
  }

  @override
  void dispose() {
    speechToText.stop();
    dreamController.dispose();
    super.dispose();
  }

  String get statusText {
    if (speechToText.isListening) {
      return "Listening...";
    }
    if (_speechEnabled) {
      return "Tap mic to start";
    }
    return "Speech not available";
  }

  void _handleMicPress() {
    if (speechToText.isListening) {
      _stopListening();
    } else {
      _startListening();
    }
  }

  Color get micBackgroundColor {
    if (speechToText.isListening) {
      return Colors.red;
    }
    return const Color(0xFF6C63FF);
  }

  IconData get micIcon {
    if (speechToText.isListening) {
      return Icons.mic;
    }
    return Icons.mic_none;
  }

  Color get statusColor {
    if (speechToText.isListening) {
      return Colors.red;
    }
    return Colors.white70;
  }

  String get displayTitle {
    if (title != null) {
      return title!;
    }
    return 'No title generated';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "🌙 Luma",
          style: TextStyle(
            color: Color(0xFFE6EAF0),
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF0B132B),
        foregroundColor: const Color(0xFFE6E6FF),
        elevation: 0,
      ),
      body: Stack(
        children: [
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF0B132B), Color(0xFF6C63FF)],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(30),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const Text(
                      "Tap the mic and speak your dream",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 40),
                    AvatarGlow(
                      startDelay: const Duration(milliseconds: 1000),
                      glowColor: Colors.white,
                      glowShape: BoxShape.circle,
                      animate: speechToText.isListening,
                      curve: Curves.fastOutSlowIn,
                      duration: const Duration(milliseconds: 2000),
                      repeat: true,
                      child: Material(
                        elevation: 8.0,
                        shape: const CircleBorder(),
                        color: Colors.transparent,
                        child: ElevatedButton(
                          onPressed: _speechEnabled ? _handleMicPress : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: micBackgroundColor,
                            shape: const CircleBorder(),
                            padding: const EdgeInsets.all(40),
                          ),
                          child: Icon(
                            micIcon,
                            size: 60,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      statusText,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 18,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 40),
                    TextField(
                      controller: dreamController,
                      maxLines: 8,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        hintText: "Your words appear here live as you speak",
                        hintStyle: TextStyle(color: Colors.white60),
                        border: OutlineInputBorder(),
                        filled: true,
                        fillColor: Colors.white10,
                      ),
                    ),
                    const SizedBox(height: 40),
                    ElevatedButton(
                      onPressed: loading ? null : generateDream,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6C63FF),
                        minimumSize: const Size(double.infinity, 60),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: const Text(
                        "Create My Dream",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    if (errorMessage != null)
                      Text(
                        errorMessage!,
                        style: const TextStyle(color: Colors.red, fontSize: 16),
                      ),
                    if (generationSuccess) ...[
                      const SizedBox(height: 30),
                      if (dreamImage != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.memory(
                              dreamImage!,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      const SizedBox(height: 24),
                      if (dreamText != null)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white24),
                          ),
                          child: Text(
                            dreamText!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              height: 1.4,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      const SizedBox(height: 32),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Dream Title ✨',
                            style: TextStyle(color: Colors.white70, fontSize: 16),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.07),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.white30),
                            ),
                            child: Text(
                              displayTitle,
                              style: const TextStyle(color: Colors.white, fontSize: 17),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 32),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Main feeling:',
                            style: TextStyle(color: Colors.white70, fontSize: 16),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 10,
                            runSpacing: 12,
                            children: moodOptions.map((mood) {
                              final isSelected = selectedMood == mood;
                              return ChoiceChip(
                                label: Text(mood),
                                selected: isSelected,
                                onSelected: null,
                                selectedColor: const Color(0xFF9575CD),
                                backgroundColor: Colors.white.withOpacity(0.12),
                                labelStyle: TextStyle(
                                  color: Colors.black,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Share in community",
                            style: TextStyle(color: Colors.white70, fontSize: 16),
                          ),
                          Switch(
                            value: share,
                            onChanged: (value) {
                              setState(() {
                                share = value;
                              });
                            },
                            activeColor: Colors.green,
                          ),
                        ],
                      ),

                      const SizedBox(height: 32),

                      ElevatedButton(
                        onPressed: loading ? null : saveDream,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: share ? Colors.teal : Colors.green,
                          minimumSize: const Size(double.infinity, 60),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: Text(
                          share ? "Save & Share" : "Save This Dream",
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (loading)
            Container(
              color: Colors.black54,
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6C63FF)),
                      strokeWidth: 5,
                    ),
                    SizedBox(height: 24),
                    Text(
                      "Processing...",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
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