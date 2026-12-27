// Copyright 2026 Paul Maddern (paul@arcadegeek.co.uk)
(function () {
  function openViewer(el, number) {
    var img = el.querySelector('img');
    // The plain image is left in place if the viewer can't be used.
    if (!img || typeof OpenSeadragon === 'undefined') {
      return;
    }
    var url = img.src;
    el.removeChild(img);
    el.className += ' landscape-active';
    // The overview goes underneath, so that it doesn't cover the landscape.
    var overview = document.createElement('div');
    overview.className = 'landscape-overview';
    var navigator = document.createElement('div');
    navigator.id = 'landscape-navigator-' + number;
    navigator.className = 'landscape-navigator';
    overview.appendChild(navigator);
    el.parentNode.insertBefore(overview, el.nextSibling);
    var viewer = OpenSeadragon({
      element: el,
      prefixUrl: '',
      drawer: 'canvas',
      tileSources: { type: 'image', url: url },
      background: '#000000',
      showNavigationControl: false,
      showNavigator: true,
      navigatorId: navigator.id,
      navigatorAutoFade: false,
      navigatorBackground: '#000000',
      navigatorOpacity: 1,
      visibilityRatio: 1,
      constrainDuringPan: true,
      homeFillsViewer: false,
      minZoomImageRatio: 1,
      maxZoomPixelRatio: 6,
      minScrollDeltaTime: -1,
      immediateRender: true,
      animationTime: 0.3,
      imageSmoothingEnabled: false,
      gestureSettingsMouse: {
        clickToZoom: false,
        dblClickToZoom: true,
        flickEnabled: true
      }
    });
    // There are several viewers on the page, so the wheel only zooms while Ctrl
    // or Cmd is held down (or for a pinch). Otherwise it scrolls the page.
    viewer.addHandler('canvas-scroll', function (event) {
      var original = event.originalEvent;
      if (!original.ctrlKey && !original.metaKey) {
        event.preventDefaultAction = true;
        event.preventDefault = false;
      }
    });
    viewer.addHandler('open', function () {
      var viewport = viewer.viewport;
      var image = viewer.world.getItemAt(0).getContentSize();
      var box = viewport.getContainerSize();
      // Begin at the start of the level, with the full height in view.
      var height = image.y / image.x;
      viewport.fitBounds(
        new OpenSeadragon.Rect(0, 0, height * box.x / box.y, height), true);
    });
  }

  function init() {
    var viewers = document.querySelectorAll('.landscape-viewer');
    for (var i = 0; i < viewers.length; i++) {
      openViewer(viewers[i], i);
    }
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
  } else {
    init();
  }
})();
