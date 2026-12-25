#!/bin/bash
set -ex

start-xvfb-with-max-resolution 1024 768
start-stumpwm
stumpwm-cmd mode-line
open-test-window
open-test-window
stumpwm-cmd fullscreen

stumpwm-cmd eval '
(let* ((win (current-window))
       (head (stumpwm::window-head win))
       (bar (stumpwm::mode-line-window (stumpwm::head-mode-line head)))
       (root (stumpwm::screen-root (current-screen))))
  (flet ((above-bar-p ()
           (let ((stack (xlib:query-tree root)))
             (> (position (xlib:window-id (stumpwm::window-parent win))
                          stack :key (function xlib:window-id))
                (position (xlib:window-id bar) stack :key (function xlib:window-id))))))
    (with-open-file (out "stack-order" :direction :output :if-exists :supersede)
      (dotimes (i 3)
        (write-char (if (above-bar-p) #\F #\B) out)
        (when (< i 2) (stumpwm::other-window))))))'
# The fullscreen window, then the bar, then the fullscreen window must be above.
test "$(cat stack-order)" = FBF
