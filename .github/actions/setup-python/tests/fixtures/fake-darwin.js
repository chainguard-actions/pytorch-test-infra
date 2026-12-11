// Preloaded via NODE_OPTIONS=--require so the action's macOS-only guard can be
// exercised on the Linux act runner. Only overrides process.platform.
Object.defineProperty(process, 'platform', { value: 'darwin' });
