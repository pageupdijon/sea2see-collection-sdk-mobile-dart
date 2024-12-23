import 'dart:io';

void main(List<String> args) async {
  // Ensure a URL parameter is provided
  if (args.isEmpty) {
    print('Usage: dart script.dart <publish_to_url>');
    exit(1);
  }

  final publishToUrl = args[0];

  // Initialize variables
  final errorFolders = <String>[];
  int totalFolders = 0;

  // Recursive function to process directories
  Future<void> checkDirectory(Directory currentDir) async {
    await for (var entity in currentDir.list()) {
      if (entity is Directory) {
        // Ignore folders named "example"
        if (entity.path.split(Platform.pathSeparator).last == 'example') {
          continue;
        }

        final pubspecFile = File('${entity.path}/pubspec.yaml');
        if (await pubspecFile.exists()) {
          final pubspecContent = await pubspecFile.readAsString();

          // Check for any publish_to field
          if (RegExp(r'^publish_to:', multiLine: true)
              .hasMatch(pubspecContent)) {
            // Verify if it matches the provided URL
            if (!RegExp(r'publish_to:\s' + publishToUrl, multiLine: true)
                .hasMatch(pubspecContent)) {
              errorFolders.add(entity.path);
            }
          } else {
            errorFolders.add(entity.path);
          }

          // Increment the total folder count
          totalFolders++;
        }

        // Recursively check subdirectories
        await checkDirectory(entity);
      }
    }
  }

  // Start checking from the base directory
  final baseDir = Directory('packages');
  if (!await baseDir.exists()) {
    print('Base directory "packages" does not exist.');
    exit(1);
  }

  await checkDirectory(baseDir);

  // Output results
  if (errorFolders.isEmpty) {
    print('All $totalFolders folders contain the correct publish_to URL.');
    exit(0);
  } else {
    print('Errors found in the following folders:');
    for (var folder in errorFolders) {
      print(folder);
    }
    exit(1);
  }
}
