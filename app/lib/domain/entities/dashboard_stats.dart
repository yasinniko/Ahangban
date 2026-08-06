/// Aggregated library / queue metrics for the Home dashboard.
///
/// Counts are produced by SQL on the Drift background isolate — never by
/// scanning full entity lists on the UI thread.
class DashboardStats {
  const DashboardStats({
    this.totalSongs = 0,
    this.missingTags = 0,
    this.corruptedFiles = 0,
    this.duplicateGroups = 0,
    this.pendingJobs = 0,
    this.runningJobs = 0,
    this.completedJobs = 0,
    this.failedJobs = 0,
  });

  final int totalSongs;
  final int missingTags;
  final int corruptedFiles;
  final int duplicateGroups;
  final int pendingJobs;
  final int runningJobs;
  final int completedJobs;
  final int failedJobs;

  int get activeJobs => runningJobs;
  int get actionableJobs => pendingJobs + runningJobs;
}
