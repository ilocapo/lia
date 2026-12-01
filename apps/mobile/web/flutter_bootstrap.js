{{flutter_js}}
{{flutter_build_config}}

// No `serviceWorkerSettings` on purpose: offline support is lia-sw.js,
// registered in index.html. Flutter's own service worker is only a stub that
// removes itself.
_flutter.loader.load({
  onEntrypointLoaded: async function (engineInitializer) {
    const appRunner = await engineInitializer.initializeEngine();
    await appRunner.runApp();
    // The app has drawn its first frame: remove the loading screen.
    const loading = document.getElementById('lia-loading');
    if (loading) loading.remove();
  },
});
