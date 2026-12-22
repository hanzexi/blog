(function () {
    "use strict";

    var root = document.documentElement;
    var reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)");
    var themeToggle = document.getElementById("theme-toggle");
    var themeMeta = document.querySelector('meta[name="theme-color"]');

    var syncThemeUI = function () {
        var dark = root.dataset.theme === "dark";
        if (themeToggle) {
            var label = dark ? "切换到浅色模式" : "切换到深色模式";
            themeToggle.setAttribute("aria-label", label);
            themeToggle.title = label + " (Alt + T)";
        }
        if (themeMeta) {
            themeMeta.setAttribute("content", dark ? "#0f1814" : "#f5f1e7");
        }
    };

    if (themeToggle) {
        themeToggle.addEventListener("click", function () {
            var next = root.dataset.theme === "dark" ? "light" : "dark";
            root.dataset.theme = next;
            try {
                localStorage.setItem("pref-theme", next);
            } catch (error) {
                /* Storage can be unavailable in private browsing modes. */
            }
            syncThemeUI();
        });
    }
    syncThemeUI();

    var header = document.getElementById("site-header");
    var topLink = document.getElementById("top-link");
    var scrollTicking = false;

    var updateOnScroll = function () {
        if (header) {
            header.classList.toggle("is-scrolled", window.scrollY > 12);
        }
        if (topLink) {
            var threshold = Math.max(480, window.innerHeight * 0.65);
            topLink.classList.toggle("hidden", window.scrollY < threshold);
        }
        scrollTicking = false;
    };

    var requestScrollUpdate = function () {
        if (!scrollTicking) {
            scrollTicking = true;
            window.requestAnimationFrame(updateOnScroll);
        }
    };

    window.addEventListener("scroll", requestScrollUpdate, { passive: true });
    window.addEventListener("resize", requestScrollUpdate);
    updateOnScroll();

    document.querySelectorAll('a[href^="#"]').forEach(function (anchor) {
        anchor.addEventListener("click", function (event) {
            var href = this.getAttribute("href");
            if (!href || href === "#") {
                return;
            }

            var id = href.slice(1);
            try {
                id = decodeURIComponent(id);
            } catch (error) {
                /* Keep the raw fragment when it is not valid percent-encoding. */
            }

            var target = document.getElementById(id);
            if (!target) {
                return;
            }

            event.preventDefault();
            var behavior = reduceMotion.matches ? "auto" : "smooth";
            if (id === "top") {
                window.scrollTo({ top: 0, behavior: behavior });
                history.replaceState(null, "", window.location.pathname + window.location.search);
                return;
            }

            target.scrollIntoView({ behavior: behavior, block: "start" });
            if (target.tabIndex < 0 && !target.hasAttribute("tabindex")) {
                target.setAttribute("tabindex", "-1");
            }
            target.focus({ preventScroll: true });
            history.pushState(null, "", "#" + encodeURIComponent(id));
        });
    });

    document.querySelectorAll(".post-content pre > code").forEach(function (codeBlock) {
        var pre = codeBlock.closest("pre");
        var highlight = pre ? pre.closest(".highlight") : null;
        var container = highlight || (pre ? pre.parentElement : null);
        if (!container || container.dataset.copyReady === "true") {
            return;
        }

        if (highlight) {
            var codeCell = highlight.querySelector("td.lntd:last-child code");
            if (codeCell && codeCell !== codeBlock) {
                return;
            }
        }

        container.dataset.copyReady = "true";
        var button = document.createElement("button");
        button.type = "button";
        button.className = "copy-code";
        button.textContent = "复制代码";
        button.setAttribute("aria-label", "复制代码");
        container.appendChild(button);

        var resetTimer;
        var showResult = function (message, succeeded) {
            window.clearTimeout(resetTimer);
            button.textContent = message;
            button.classList.toggle("copied", succeeded);
            button.setAttribute("aria-label", message);
            resetTimer = window.setTimeout(function () {
                button.textContent = "复制代码";
                button.classList.remove("copied");
                button.setAttribute("aria-label", "复制代码");
            }, 1800);
        };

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

        button.addEventListener("click", async function () {
            var text = codeBlock.textContent;
            var copied = false;
            if (navigator.clipboard && window.isSecureContext) {
                try {
                    await navigator.clipboard.writeText(text);
                    copied = true;
                } catch (error) {
                    copied = false;
                }
            }
            if (!copied) {
                copied = fallbackCopy(text);
            }
            showResult(copied ? "已复制" : "复制失败", copied);
        });
    });

    var tocPanels = Array.from(document.querySelectorAll(".toc"));
    if (tocPanels.length && window.matchMedia("(max-width: 1159px)").matches) {
        tocPanels.forEach(function (panel) {
            panel.open = false;
        });
    }

    var tocLinks = Array.from(document.querySelectorAll(".toc a[href^='#']"));
    var headings = Array.from(document.querySelectorAll(".post-content h2[id], .post-content h3[id], .post-content h4[id]"));
    if (tocLinks.length && headings.length) {
        var tocTicking = false;
        var updateToc = function () {
            var offset = 148;
            var current = null;
            for (var i = 0; i < headings.length; i++) {
                if (headings[i].getBoundingClientRect().top - offset <= 0) {
                    current = headings[i];
                } else {
                    break;
                }
            }
            if (window.scrollY < 96) {
                current = null;
            }

            tocLinks.forEach(function (link) {
                var id = link.getAttribute("href").slice(1);
                try {
                    id = decodeURIComponent(id);
                } catch (error) {
                    /* Compare the raw fragment if decoding fails. */
                }
                var active = Boolean(current && current.id === id);
                link.classList.toggle("is-active", active);
                if (active) {
                    link.setAttribute("aria-current", "location");
                } else {
                    link.removeAttribute("aria-current");
                }
            });
            tocTicking = false;
        };

        var requestTocUpdate = function () {
            if (!tocTicking) {
                tocTicking = true;
                window.requestAnimationFrame(updateToc);
            }
        };

        window.addEventListener("scroll", requestTocUpdate, { passive: true });
        window.addEventListener("resize", requestTocUpdate);
        updateToc();
    }

    var filterButtons = Array.from(document.querySelectorAll(".topic-filter__btn"));
    var noteCards = Array.from(document.querySelectorAll("#notesGrid .note-card"));
    if (filterButtons.length && noteCards.length) {
        var libraryStatus = document.getElementById("libraryStatus");
        var libraryEmpty = document.getElementById("libraryEmpty");

        var applyFilter = function (filter) {
            var shown = 0;
            var firstVisible = null;

            noteCards.forEach(function (card) {
                var topics = (card.dataset.topics || "").split("|");
                var match = filter === "all" || topics.indexOf(filter) !== -1;
                card.hidden = !match;
                card.classList.remove("note-card--lead");
                if (match) {
                    if (!firstVisible) {
                        firstVisible = card;
                    }
                    shown += 1;
                }
            });

            if (firstVisible) {
                firstVisible.classList.add("note-card--lead");
            }
            if (libraryEmpty) {
                libraryEmpty.hidden = shown > 0;
            }
            if (libraryStatus) {
                var activeButton = filterButtons.find(function (button) {
                    return button.dataset.filter === filter;
                });
                var label = activeButton ? activeButton.dataset.label || "当前" : "当前";
                libraryStatus.textContent = filter === "all" ? "共 " + shown + " 篇笔记" : label + " 主题 · " + shown + " 篇笔记";
            }
        };

        filterButtons.forEach(function (button) {
            button.addEventListener("click", function () {
                filterButtons.forEach(function (item) {
                    var active = item === button;
                    item.classList.toggle("is-active", active);
                    item.setAttribute("aria-pressed", active ? "true" : "false");
                });
                applyFilter(button.dataset.filter || "all");
            });
        });
    }

    var searchInput = document.getElementById("searchInput");
    var searchResults = document.getElementById("searchResults");
    var searchState = document.getElementById("searchState");
    if (searchInput && searchResults && searchState) {
        var initialSearchText = searchState.textContent;
        var searchTimer;
        var updateSearchState = function () {
            var query = searchInput.value.trim();
            var count = searchResults.querySelectorAll("li").length;

            if (searchInput.disabled) {
                searchState.textContent = "正在载入检索索引…";
                return;
            }
            if (!query) {
                searchState.textContent = initialSearchText;
                return;
            }
            if (!count) {
                searchState.textContent = "没有找到与「" + query + "」相关的笔记，换个关键词试试。";
                return;
            }
            searchState.textContent = "找到 " + count + " 篇与「" + query + "」相关的笔记。";
        };
        var scheduleSearchState = function () {
            window.clearTimeout(searchTimer);
            searchTimer = window.setTimeout(updateSearchState, 130);
        };

        searchInput.addEventListener("input", scheduleSearchState);
        searchInput.addEventListener("search", scheduleSearchState);
        document.addEventListener("keydown", function (event) {
            if (event.key === "Escape" && document.activeElement === searchInput) {
                window.setTimeout(updateSearchState, 0);
            }
        });
        new MutationObserver(scheduleSearchState).observe(searchResults, { childList: true });
        new MutationObserver(scheduleSearchState).observe(searchInput, {
            attributes: true,
            attributeFilter: ["disabled"]
        });

        document.querySelectorAll(".search-suggestion").forEach(function (button) {
            button.addEventListener("click", function () {
                searchInput.value = button.dataset.query || button.textContent.trim();
                searchInput.dispatchEvent(new Event("input", { bubbles: true }));
                searchInput.focus();
            });
        });

        updateSearchState();
    }
})();
