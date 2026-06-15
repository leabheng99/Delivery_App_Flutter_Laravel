import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: Text('Image Offline and Online Example')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              // Offline (Local) Image
              const Text('Offline Image:', style: TextStyle(fontSize: 18)),
              const SizedBox(height: 10),
              Image.asset(
                'assets/local_image.png',
                width: 150,
                height: 150,
              ),
              const SizedBox(height: 20),

              // Online (Network) Image
              Text('Online Image:', style: TextStyle(fontSize: 18)),
              SizedBox(height: 10),
              Image.network(
                'https://dummyimage.com/150x150/0f0/000',
                width: 150,
                height: 150,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Center(
                    child: CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                          (loadingProgress.expectedTotalBytes ?? 1)
                          : null,
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return const Text(
                    'Failed to load image',
                    style: TextStyle(color: Colors.red),
                  );
                },
              ),

            ],
          ),
        ),
      ),
    );
  }
}