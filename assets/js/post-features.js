(function () {
    "use strict";

    var progressBar = document.querySelector(".reading-progress");
    if (progressBar) {
        var progressFill = progressBar.querySelector("span");
        var progressTicking = false;

        var updateProgress = function () {
            var scrollable = document.documentElement.scrollHeight - window.innerHeight;
            var progress = scrollable > 0 ? window.scrollY / scrollable : 0;
            progress = Math.min(1, Math.max(0, progress));
            progressFill.style.transform = "scaleX(" + progress + ")";
            progressTicking = false;
        };

        var requestProgressUpdate = function () {
            if (!progressTicking) {
                progressTicking = true;
                window.requestAnimationFrame(updateProgress);
            }
        };

        window.addEventListener("scroll", requestProgressUpdate, { passive: true });
        window.addEventListener("resize", requestProgressUpdate);
        updateProgress();
    }

    var copyButtons = document.querySelectorAll(".share-copy");
    if (copyButtons.length) {
        var feedback = document.querySelector(".share-feedback");

        var fallbackCopy = function (text) {
            var textarea = document.createElement("textarea");
            textarea.value = text;
            textarea.setAttribute("readonly", "");
            textarea.style.position = "fixed";
            textarea.style.top = "0";
            textarea.style.left = "-9999px";
            document.body.appendChild(textarea);
            textarea.select();
            textarea.setSelectionRange(0, text.length);

            var copied = false;
            try {
                copied = document.execCommand("copy");
            } catch (error) {
                copied = false;
            }

            textarea.remove();
            return copied;
        };

        copyButtons.forEach(function (button) {
            var label = button.querySelector("[data-share-label]");
            var originalLabel = label ? label.textContent : "";
            var resetTimer;

            var showResult = function (message, succeeded) {
                window.clearTimeout(resetTimer);
                button.classList.toggle("copied", succeeded);
                if (label) {
                    label.textContent = message;
                }
                button.setAttribute("aria-label", message);
                button.title = message;
                if (feedback) {
                    feedback.textContent = message;
                }

                resetTimer = window.setTimeout(function () {
                    button.classList.remove("copied");
                    if (label) {
                        label.textContent = originalLabel;
                    }
                    button.setAttribute("aria-label", originalLabel);
                    button.title = originalLabel;
                }, 2000);
            };

            button.addEventListener("click", async function () {
                var url = button.dataset.url || window.location.href;
                var copied = false;

                if (navigator.clipboard && window.isSecureContext) {
                    try {
                        await navigator.clipboard.writeText(url);
                        copied = true;
                    } catch (error) {
                        copied = false;
                    }
                }

                if (!copied) {
                    copied = fallbackCopy(url);
                }

                showResult(copied ? "已复制" : "复制失败", copied);
            });
        });
    }

    var nativeButtons = document.querySelectorAll(".share-native");
    if (nativeButtons.length && typeof navigator.share === "function") {
        nativeButtons.forEach(function (button) {
            button.hidden = false;
            button.addEventListener("click", async function () {
                try {
                    await navigator.share({
                        title: button.dataset.title || document.title,
                        text: button.dataset.title || document.title,
                        url: button.dataset.url || window.location.href
                    });
                } catch (error) {
                    if (!error || error.name !== "AbortError") {
                        console.warn("分享失败：", error);
                    }
                }
            });
        });
    }
})();
