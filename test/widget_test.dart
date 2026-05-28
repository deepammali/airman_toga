// This file runs all unit tests. 
// Individual unit tests are in test/unit/

import 'unit/study_progress_test.dart' as study_progress;
import 'unit/notes_sync_test.dart' as notes_sync;
import 'unit/notification_test.dart' as notification;

void main() {
  study_progress.main();
  notes_sync.main();
  notification.main();
}
