# Upload Directory

This directory is used for storing uploaded files.

## Structure

```
uploads/
├── profiles/     # User profile photos
├── messages/     # Message attachments
├── stories/      # Story media
├── bots/         # Bot media files
└── gifts/        # Gift icons and animations
```

## Security Notes

- Do NOT allow direct PHP execution in this directory
- Validate all file types before saving
- Generate random file names to prevent enumeration
- Set proper permissions (755 for directories, 644 for files)
