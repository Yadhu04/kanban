import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class FileStorageDataSource {
  final FirebaseStorage storage;
  FileStorageDataSource({required this.storage});

  // Returns the download URL after upload
  Future<String> uploadAttachment(
      String taskId, File file, Function(double)? onProgress) async {
    final ref =
        storage.ref().child('attachments/$taskId/${file.path.split('/').last}');
    final uploadTask = ref.putFile(file);

    if (onProgress != null) {
      uploadTask.snapshotEvents.listen((event) {
        double progress = event.bytesTransferred /
            (event.totalBytes == 0 ? 1 : event.totalBytes);
        onProgress(progress);
      });
    }

    await uploadTask;
    return await ref.getDownloadURL();
  }
}
