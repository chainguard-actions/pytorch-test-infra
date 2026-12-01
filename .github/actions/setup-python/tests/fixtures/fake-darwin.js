// Preloaded via NODE_OPTIONS=--require so the macOS-only action can be
// exercised on the Linux act runner. Only overrides process.platform.
Object.defineProperty(process, 'platform', { value: 'darwin' });
