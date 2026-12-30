//
//  CHMilkyWay.m
//  Houdini27 — MilkyWay port (Mac-style app windows over SpringBoard).
//
//  Logic adapted from MilkyWayReborn by 34306 (iOS 17+ multitasking tweak,
//  originally MilkyWay2 by akusio). Instead of hooking SpringBoard classes
//  this port drives the same FBScene hosting primitives through RemoteCall:
//  it creates one titled floating UIWindow per app (up to four), hosts each
//  app's real scene inside the window through the stage-strip helpers, and
//  gives every window a Mac-like title bar with a close control.
//

#import "CHMilkyWay.h"
#import "CHRemote.h"
#import "../cyanide_status/stagestrip.h"
#import <UIKit/UIKit.h>
#import <math.h>
#import <stdio.h>
#import <string.h>

static const int kMWMaxWindows = 4;

static uint64_t mw_window_scene(uint64_t app)
{
    uint64_t win = r_is_objc_ptr(app) ? r_msg2_main(app, "keyWindow", 0, 0, 0, 0) : 0;
    if (!r_is_objc_ptr(win)) {
        uint64_t wins = r_is_objc_ptr(app) ? r_msg2_main(app, "windows", 0, 0, 0, 0) : 0;
        uint64_t count = r_is_objc_ptr(wins) ? r_msg2_main(wins, "count", 0, 0, 0, 0) : 0;
        if (count > 0 && count < 64)
            win = r_msg2_main(wins, "objectAtIndex:", 0, 0, 0, 0);
    }
    return r_is_objc_ptr(win) ? r_msg2_main(win, "windowScene", 0, 0, 0, 0) : 0;
}

static uint64_t mw_make_window(uint64_t scene, double level)
{
    uint64_t UIWindow = r_class("UIWindow");
    uint64_t alloc = r_is_objc_ptr(UIWindow) ? r_msg2_main(UIWindow, "alloc", 0, 0, 0, 0) : 0;
    uint64_t win = (r_is_objc_ptr(alloc) && r_is_objc_ptr(scene))
        ? r_msg2_main(alloc, "initWithWindowScene:", scene, 0, 0, 0) : 0;
    if (!r_is_objc_ptr(win)) return 0;
    double lvl = level;
    r_msg2_main_raw(win, "setWindowLevel:", &lvl, sizeof(lvl), NULL, 0, NULL, 0, NULL, 0);
    r_msg2_main(win, "setOpaque:", 0, 0, 0, 0);
    r_msg2_main(win, "setUserInteractionEnabled:", 1, 0, 0, 0);
    return win;
}

static void mw_set_frame(uint64_t view, double x, double y, double w, double h)
{
    if (!r_is_objc_ptr(view)) return;
    double rect[4] = { x, y, w, h };
    r_msg2_main_raw(view, "setFrame:", rect, sizeof(rect), NULL, 0, NULL, 0, NULL, 0);
}

static uint64_t mw_color(double red, double green, double blue, double alpha)
{
    uint64_t UIColor = r_class("UIColor");
    if (!r_is_objc_ptr(UIColor)) return 0;
    return r_msg2_main_raw(UIColor, "colorWithRed:green:blue:alpha:",
                           &red, sizeof(red), &green, sizeof(green),
                           &blue, sizeof(blue), &alpha, sizeof(alpha));
}

static uint64_t mw_assoc(uint64_t obj, const char *keyName)
{
    uint64_t key = r_sel(keyName);
    if (!r_is_objc_ptr(obj) || !key) return 0;
    return r_dlsym_call(R_TIMEOUT, "objc_getAssociatedObject",
                        obj, key, 0, 0, 0, 0, 0, 0);
}

static void mw_set_assoc(uint64_t obj, const char *keyName, uint64_t value)
{
    uint64_t key = r_sel(keyName);
    if (!r_is_objc_ptr(obj) || !key) return;
    r_dlsym_call(R_TIMEOUT, "objc_setAssociatedObject",
                 obj, key, value, 1 /* RETAIN_NONATOMIC */, 0, 0, 0, 0);
}

static void mw_retain_action(uint64_t owner, uint64_t target)
{
    if (!r_is_objc_ptr(owner) || !r_is_objc_ptr(target)) return;
    uint64_t key = r_sel("chMilkyWayActionTargets");
    if (!key) return;
    uint64_t arr = r_dlsym_call(R_TIMEOUT, "objc_getAssociatedObject",
                                owner, key, 0, 0, 0, 0, 0, 0);
    if (!r_is_objc_ptr(arr)) {
        uint64_t NSMutableArray = r_class("NSMutableArray");
        arr = r_is_objc_ptr(NSMutableArray)
            ? r_msg2_main(NSMutableArray, "array", 0, 0, 0, 0) : 0;
        if (!r_is_objc_ptr(arr)) return;
        r_dlsym_call(R_TIMEOUT, "objc_setAssociatedObject",
                     owner, key, arr, 1, 0, 0, 0, 0);
    }
    r_msg2_main(arr, "addObject:", target, 0, 0, 0);
}

static void mw_add_action(uint64_t control, uint64_t inv)
{
    if (!r_is_objc_ptr(control) || !r_is_objc_ptr(inv)) return;
    uint64_t invokeSel = r_sel("invoke");
    if (!invokeSel) return;
    r_msg2_main(control, "addTarget:action:forControlEvents:",
                inv, invokeSel, 64 /* UIControlEventTouchUpInside */, 0);
    mw_retain_action(control, inv);
}

static void mw_style_layer(uint64_t view, double cornerRadius, uint64_t borderColor)
{
    if (!r_is_objc_ptr(view)) return;
    r_msg2_main(view, "setClipsToBounds:", 1, 0, 0, 0);
    uint64_t layer = r_msg2_main(view, "layer", 0, 0, 0, 0);
    if (!r_is_objc_ptr(layer)) return;
    double radius = cornerRadius;
    r_msg2_main_raw(layer, "setCornerRadius:", &radius, sizeof(radius),
                    NULL, 0, NULL, 0, NULL, 0);
    r_msg2_main(layer, "setMasksToBounds:", 1, 0, 0, 0);
    if (r_is_objc_ptr(borderColor)) {
        uint64_t cg = r_msg2_main(borderColor, "CGColor", 0, 0, 0, 0);
        if (r_is_objc_ptr(cg))
            r_msg2_main(layer, "setBorderColor:", cg, 0, 0, 0);
    }
    double width = 1.0;
    r_msg2_main_raw(layer, "setBorderWidth:", &width, sizeof(width),
                    NULL, 0, NULL, 0, NULL, 0);
}

bool ch_milkyway_stop(void)
{
    uint64_t UIApplication = r_class("UIApplication");
    uint64_t app = r_is_objc_ptr(UIApplication)
        ? r_msg2_main(UIApplication, "sharedApplication", 0, 0, 0, 0) : 0;
    // Detach hosted scene views while the windows are still retained. Clearing
    // the window array first would release their host views underneath the
    // stage-strip cleanup code.
    stagestrip_milkyway_close_all();
    if (r_is_objc_ptr(app)) {
        uint64_t wins = mw_assoc(app, "chMilkyWayWindows");
        if (r_is_objc_ptr(wins)) {
            uint64_t count = r_msg2_main(wins, "count", 0, 0, 0, 0);
            for (uint64_t i = 0; i < count && i < (uint64_t)kMWMaxWindows + 1; i++) {
                uint64_t win = r_msg2_main(wins, "objectAtIndex:", i, 0, 0, 0);
                if (!r_is_objc_ptr(win)) continue;
                r_msg2_main(win, "setHidden:", 1, 0, 0, 0);
                r_msg2_main(win, "removeFromSuperview", 0, 0, 0, 0);
            }
            r_msg2_main(wins, "removeAllObjects", 0, 0, 0, 0);
        }
        mw_set_assoc(app, "chMilkyWayWindows", 0);
    }
    ch_logf("[MILKYWAY] stopped");
    return true;
}

bool ch_milkyway_apply(double windowScale, double cornerRadius, const char *spec)
{
    uint64_t UIApplication = r_class("UIApplication");
    uint64_t app = r_is_objc_ptr(UIApplication)
        ? r_msg2_main(UIApplication, "sharedApplication", 0, 0, 0, 0) : 0;
    uint64_t scene = r_is_objc_ptr(app) ? mw_window_scene(app) : 0;
    if (!r_is_objc_ptr(app) || !r_is_objc_ptr(scene)) {
        ch_logf("[MILKYWAY] SpringBoard window scene unavailable");
        return false;
    }
    if (!spec || !*spec) {
        ch_logf("[MILKYWAY] no apps configured");
        return false;
    }

    ch_milkyway_stop();

    char bids[kMWMaxWindows][128] = {{0}};
    char names[kMWMaxWindows][128] = {{0}};
    int count = 0;
    char copy[1024] = {0};
    strncpy(copy, spec, sizeof(copy) - 1);
    for (char *save = NULL, *line = strtok_r(copy, "\n", &save);
         line && count < kMWMaxWindows;
         line = strtok_r(NULL, "\n", &save)) {
        char *bar = strchr(line, '|');
        if (bar) {
            *bar = '\0';
            snprintf(bids[count], sizeof(bids[count]), "%s", line);
            snprintf(names[count], sizeof(names[count]), "%s", bar + 1);
        } else {
            snprintf(bids[count], sizeof(bids[count]), "%s", line);
            snprintf(names[count], sizeof(names[count]), "%s", line);
        }
        if (bids[count][0]) count++;
    }
    if (count <= 0) {
        ch_logf("[MILKYWAY] no apps configured");
        return false;
    }

    double scale = windowScale;
    if (!(scale >= 0.45 && scale <= 0.95)) scale = 0.72;
    double radius = cornerRadius;
    if (!(radius >= 8.0 && radius <= 30.0)) radius = 18.0;

    CGRect screen = UIScreen.mainScreen.bounds;
    double sw = isfinite(screen.size.width) && screen.size.width >= 200.0 ? screen.size.width : 390.0;
    double sh = isfinite(screen.size.height) && screen.size.height >= 200.0 ? screen.size.height : 844.0;

    int cols = count == 1 ? 1 : 2;
    int rows = (count + cols - 1) / cols;
    double margin = 8.0;
    double topInset = 54.0;
    double availW = sw - margin * 2.0;
    double availH = sh - topInset - margin;
    double cellW = availW / (double)cols;
    double cellH = availH / (double)rows;
    double winW = fmin(sw * scale, cellW - 8.0);
    if (winW < 170.0) winW = fmax(170.0, fmin(cellW - 4.0, cellW));
    double titleH = 34.0;
    double winH = fmin(cellH - 8.0, winW * 0.88 + titleH);
    if (winH < 150.0) winH = fmin(cellH - 4.0, 150.0);
    if (winH < titleH + 60.0) winH = titleH + 60.0;

    uint64_t windows = r_msg2_main(r_class("NSMutableArray"), "new", 0, 0, 0, 0);
    if (!r_is_objc_ptr(windows)) return false;

    uint64_t bg = mw_color(0.045, 0.025, 0.085, 0.98);
    uint64_t titleBg = mw_color(0.22, 0.10, 0.34, 0.97);
    uint64_t border = mw_color(1.0, 1.0, 1.0, 0.28);
    uint64_t white = mw_color(1.0, 1.0, 1.0, 0.96);
    uint64_t clear = mw_color(0.0, 0.0, 0.0, 0.0);
    uint64_t buttonBg = mw_color(1.0, 1.0, 1.0, 0.14);

    int built = 0;
    for (int i = 0; i < count; i++) {
        int col = i % cols;
        int row = i / cols;
        double x = margin + (double)col * cellW + (cellW - winW) / 2.0;
        double y = topInset + (double)row * cellH + (cellH - winH) / 2.0;

        uint64_t win = mw_make_window(scene, 1000004.0 + (double)i);
        if (!r_is_objc_ptr(win)) continue;
        mw_set_frame(win, x, y, winW, winH);
        if (r_is_objc_ptr(bg)) r_msg2_main(win, "setBackgroundColor:", bg, 0, 0, 0);
        mw_style_layer(win, radius, border);

        uint64_t UIViewController = r_class("UIViewController");
        uint64_t vcAlloc = r_is_objc_ptr(UIViewController)
            ? r_msg2_main(UIViewController, "alloc", 0, 0, 0, 0) : 0;
        uint64_t vc = r_is_objc_ptr(vcAlloc) ? r_msg2_main(vcAlloc, "init", 0, 0, 0, 0) : 0;
        uint64_t rootAlloc = r_is_objc_ptr(r_class("UIView"))
            ? r_msg2_main(r_class("UIView"), "alloc", 0, 0, 0, 0) : 0;
        double rootRect[4] = { 0.0, 0.0, winW, winH };
        uint64_t rootView = r_is_objc_ptr(rootAlloc)
            ? r_msg2_main_raw(rootAlloc, "initWithFrame:", rootRect, sizeof(rootRect),
                              NULL, 0, NULL, 0, NULL, 0) : 0;
        if (!r_is_objc_ptr(vc) || !r_is_objc_ptr(rootView)) {
            r_msg2_main(win, "setHidden:", 1, 0, 0, 0);
            continue;
        }
        r_msg2_main(vc, "setView:", rootView, 0, 0, 0);
        r_msg2_main(win, "setRootViewController:", vc, 0, 0, 0);

        double contentH = winH - titleH;
        uint64_t content = r_msg2_main(r_class("UIView"), "new", 0, 0, 0, 0);
        if (!r_is_objc_ptr(content)) {
            r_msg2_main(win, "setHidden:", 1, 0, 0, 0);
            continue;
        }
        mw_set_frame(content, 0.0, titleH, winW, contentH);
        if (r_is_objc_ptr(clear)) r_msg2_main(content, "setBackgroundColor:", clear, 0, 0, 0);
        r_msg2_main(content, "setClipsToBounds:", 1, 0, 0, 0);
        r_msg2_main(content, "setUserInteractionEnabled:", 1, 0, 0, 0);
        r_msg2_main(rootView, "addSubview:", content, 0, 0, 0);

        uint64_t titleBar = r_msg2_main(r_class("UIView"), "new", 0, 0, 0, 0);
        if (r_is_objc_ptr(titleBar)) {
            mw_set_frame(titleBar, 0.0, 0.0, winW, titleH);
            if (r_is_objc_ptr(titleBg)) r_msg2_main(titleBar, "setBackgroundColor:", titleBg, 0, 0, 0);
            r_msg2_main(titleBar, "setClipsToBounds:", 1, 0, 0, 0);
            r_msg2_main(rootView, "addSubview:", titleBar, 0, 0, 0);

            uint64_t UILabel = r_class("UILabel");
            uint64_t labelAlloc = r_is_objc_ptr(UILabel)
                ? r_msg2_main(UILabel, "alloc", 0, 0, 0, 0) : 0;
            uint64_t label = r_is_objc_ptr(labelAlloc)
                ? r_msg2_main(labelAlloc, "init", 0, 0, 0, 0) : 0;
            if (r_is_objc_ptr(label)) {
                mw_set_frame(label, 12.0, 5.0, winW - 50.0, titleH - 10.0);
                uint64_t text = r_nsstr_retained(names[i]);
                if (r_is_objc_ptr(text)) {
                    r_msg2_main(label, "setText:", text, 0, 0, 0);
                    r_msg2_main(text, "release", 0, 0, 0, 0);
                }
                if (r_is_objc_ptr(white)) r_msg2_main(label, "setTextColor:", white, 0, 0, 0);
                r_msg2_main(label, "setLineBreakMode:", 5, 0, 0, 0);
                r_msg2_main(titleBar, "addSubview:", label, 0, 0, 0);
            }

            uint64_t UIButton = r_class("UIButton");
            uint64_t closeBtn = r_is_objc_ptr(UIButton)
                ? r_msg2_main(UIButton, "buttonWithType:", 0, 0, 0, 0) : 0;
            if (r_is_objc_ptr(closeBtn)) {
                mw_set_frame(closeBtn, winW - 36.0, 3.0, 28.0, 28.0);
                uint64_t xTitle = r_nsstr_retained("×");
                if (r_is_objc_ptr(xTitle)) {
                    r_msg2_main(closeBtn, "setTitle:forState:", xTitle, 0, 0, 0);
                    r_msg2_main(xTitle, "release", 0, 0, 0, 0);
                }
                if (r_is_objc_ptr(white)) r_msg2_main(closeBtn, "setTitleColor:forState:", white, 0, 0, 0);
                if (r_is_objc_ptr(buttonBg)) r_msg2_main(closeBtn, "setBackgroundColor:", buttonBg, 0, 0, 0);
                mw_style_layer(closeBtn, 8.0, 0);
                uint8_t hide = 1;
                uint64_t hideInv = r_invocation_retained(win, "setHidden:", &hide, sizeof(hide));
                if (r_is_objc_ptr(hideInv)) {
                    r_msg2_main(hideInv, "setTarget:", win, 0, 0, 0);
                    mw_add_action(closeBtn, hideInv);
                }
                r_msg2_main(titleBar, "addSubview:", closeBtn, 0, 0, 0);
            }
        }

        if (!stagestrip_milkyway_open(i, bids[i], content, 0.0, 0.0, winW, contentH)) {
            ch_logf("[MILKYWAY] window %d (%s) has no live scene", i, bids[i]);
            r_msg2_main(win, "setHidden:", 1, 0, 0, 0);
            continue;
        }
        r_msg2_main(win, "makeKeyAndVisible", 0, 0, 0, 0);
        r_msg2_main(win, "setHidden:", 0, 0, 0, 0);
        r_msg2_main(windows, "addObject:", win, 0, 0, 0);
        built++;
    }

    if (built <= 0) {
        stagestrip_milkyway_close_all();
        ch_logf("[MILKYWAY] no windows could be created (requested %d)", count);
        return false;
    }
    mw_set_assoc(app, "chMilkyWayWindows", windows);
    ch_logf("[MILKYWAY] applied windows=%d/%d scale=%.2f radius=%.0f", built, count, scale, radius);
    return true;
}

void ch_milkyway_forget(void)
{
    // Host-side cleanup when the RemoteCall session is gone. SpringBoard-side
    // windows disappear with a respring; the next apply clears any leftovers.
    ch_logf("[MILKYWAY] local state forgotten");
}
