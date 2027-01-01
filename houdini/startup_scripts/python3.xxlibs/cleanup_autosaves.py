import os
import glob
import hou

def cleanup_files(event_type):
    if event_type != hou.hipFileEventType.AfterSave:
        return

    try:
        hip_dir = hou.getenv("HIP") or os.getcwd()
        backup_dir = os.path.join(hip_dir, "backup")

        # --- AUTOSAVE FILES ---
        autosave_pattern = os.path.join(backup_dir, "*_auto*.hip*")
        autosave_files = sorted(glob.glob(autosave_pattern), key=os.path.getmtime, reverse=True)
        deleted_autosaves = 0
        for old_file in autosave_files[10:]:
            try:
                os.remove(old_file)
                deleted_autosaves += 1
            except Exception as e:
                print(f"Could not delete autosave {old_file}: {e}")

        # --- _BAK FILES ---
        bak_pattern = os.path.join(backup_dir, "*_bak*.hip*")
        bak_files = sorted(glob.glob(bak_pattern), key=os.path.getmtime, reverse=True)
        deleted_baks = 0
        for old_file in bak_files[10:]:
            try:
                os.remove(old_file)
                deleted_baks += 1
            except Exception as e:
                print(f"Could not delete backup {old_file}: {e}")

        print(f"[Cleanup] Deleted {deleted_autosaves} autosave(s), {deleted_baks} backup(s) in /backup")

    except Exception as e:
        print("Error during cleanup:", e)

hou.hipFile.addEventCallback(cleanup_files)
