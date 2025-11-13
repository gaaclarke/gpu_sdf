import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  FragmentShader? sdfProgram;
  FragmentShader? renderProgram;

  @override
  void initState() {
    super.initState();
    loadShaders();
  }

  Future<void> loadShaders() async {
    final render = await FragmentProgram.fromAsset('shaders/sdf_renderer.frag');
    final sdf = await FragmentProgram.fromAsset('shaders/circle_sdf.frag');
    setState(() {
      sdfProgram = sdf.fragmentShader();
      renderProgram = render.fragmentShader();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: (sdfProgram != null && renderProgram != null)
            ? CustomPaint(
                painter: SDFPainter(sdfProgram!, renderProgram!),
                size: const Size(200, 200),
              )
            : const CircularProgressIndicator(),
      ),
    );
  }
}

class SDFPainter extends CustomPainter {
  SDFPainter(this.sdfShader, this.renderShader);

  final FragmentShader sdfShader;
  final FragmentShader renderShader;

  @override
  void paint(Canvas canvas, Size size) {
    final recorder = PictureRecorder();
    final sdfCanvas = Canvas(recorder);

    sdfShader.setFloat(0, size.width);
    sdfShader.setFloat(1, size.height);

    sdfCanvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..shader = sdfShader,
    );
    final picture = recorder.endRecording();
    final sdfImage = picture.toImageSync(
      size.width.toInt(),
      size.height.toInt(),
    );

    renderShader.setFloat(0, size.width);
    renderShader.setFloat(1, size.height);
    renderShader.setImageSampler(0, sdfImage);

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..shader = renderShader,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
