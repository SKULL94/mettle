{{flutter_js}}
{{flutter_build_config}}

// Some browsers hand out a WebGL context that is already lost. Flutter only falls
// back to the CPU when there is no context at all, so it would render a blank page.
function hasWorkingWebGL() {
  try {
    var canvas = document.createElement('canvas');
    var gl = canvas.getContext('webgl2') || canvas.getContext('webgl');
    if (!gl || gl.isContextLost() || !gl.getParameter(gl.VERSION)) return false;

    var release = gl.getExtension('WEBGL_lose_context');
    if (release) release.loseContext();
    return true;
  } catch (error) {
    return false;
  }
}

_flutter.loader.load({
  config: hasWorkingWebGL() ? {} : { canvasKitForceCpuOnly: true },
  serviceWorkerSettings: {
    serviceWorkerVersion: {{flutter_service_worker_version}}
  }
});
