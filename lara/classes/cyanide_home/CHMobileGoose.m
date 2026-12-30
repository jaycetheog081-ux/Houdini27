//
//  CHMobileGoose.m
//  Houdini27 — MobileGoose RemoteCall port.
//
//  Ported from pixelomer's MobileGoose concept (as used by the SileoJailed
//  RemoteCall port): a transparent SpringBoard overlay window with a walking
//  goose emoji and periodic HONK bubbles. Here the walk and bubble timing are
//  pure Core Animation keyframe animations on a SpringBoard-hosted UIWindow,
//  so no dylib injection or app-side timer is required.
//

#import "CHMobileGoose.h"
#import "CHRemote.h"
#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <math.h>
#import <stdio.h>
#import <stdlib.h>
#import <string.h>

static uint64_t mg_scene(uint64_t app)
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

static uint64_t mg_color(double r, double g, double b, double a)
{
    uint64_t UIColor = r_class("UIColor");
    if (!r_is_objc_ptr(UIColor)) return 0;
    return r_msg2_main_raw(UIColor, "colorWithRed:green:blue:alpha:",
                           &r, sizeof(r), &g, sizeof(g),
                           &b, sizeof(b), &a, sizeof(a));
}

static void mg_set_rect(uint64_t view, const char *sel, double x, double y, double w, double h)
{
    if (!r_is_objc_ptr(view) || !sel) return;
    double rect[4] = { x, y, w, h };
    r_msg2_main_raw(view, sel, rect, sizeof(rect), NULL, 0, NULL, 0, NULL, 0);
}

static void mg_set_double(uint64_t obj, const char *sel, double value)
{
    if (!r_is_objc_ptr(obj) || !sel) return;
    r_msg2_main_raw(obj, sel, &value, sizeof(value), NULL, 0, NULL, 0, NULL, 0);
}

static void mg_set_float(uint64_t obj, const char *sel, float value)
{
    if (!r_is_objc_ptr(obj) || !sel) return;
    r_msg2_main_raw(obj, sel, &value, sizeof(value), NULL, 0, NULL, 0, NULL, 0);
}

static uint64_t mg_assoc(uint64_t app)
{
    uint64_t key = r_sel("chMobileGooseWindow");
    if (!r_is_objc_ptr(app) || !key) return 0;
    return r_dlsym_call(R_TIMEOUT, "objc_getAssociatedObject",
                        app, key, 0, 0, 0, 0, 0, 0);
}

static void mg_set_assoc(uint64_t app, uint64_t window)
{
    uint64_t key = r_sel("chMobileGooseWindow");
    if (!r_is_objc_ptr(app) || !key) return;
    r_dlsym_call(R_TIMEOUT, "objc_setAssociatedObject",
                 app, key, window, 1 /* RETAIN_NONATOMIC */, 0, 0, 0, 0);
}

static uint64_t mg_label(const char *text, double fontSize, uint64_t color)
{
    uint64_t UILabel = r_class("UILabel");
    uint64_t alloc = r_is_objc_ptr(UILabel) ? r_msg2_main(UILabel, "alloc", 0, 0, 0, 0) : 0;
    uint64_t label = r_is_objc_ptr(alloc) ? r_msg2_main(alloc, "init", 0, 0, 0, 0) : 0;
    if (!r_is_objc_ptr(label)) return 0;
    uint64_t str = r_nsstr_retained(text);
    if (r_is_objc_ptr(str)) {
        r_msg2_main(label, "setText:", str, 0, 0, 0);
        r_msg2_main(str, "release", 0, 0, 0, 0);
    }
    if (r_is_objc_ptr(color)) r_msg2_main(label, "setTextColor:", color, 0, 0, 0);
    r_msg2_main(label, "setTextAlignment:", 1, 0, 0, 0);
    r_msg2_main(label, "setUserInteractionEnabled:", 0, 0, 0, 0);
    uint64_t UIFont = r_class("UIFont");
    uint64_t font = (r_is_objc_ptr(UIFont) && fontSize > 0.0)
        ? r_msg2_main_raw(UIFont, "systemFontOfSize:", &fontSize, sizeof(fontSize),
                          NULL, 0, NULL, 0, NULL, 0) : 0;
    if (r_is_objc_ptr(font)) r_msg2_main(label, "setFont:", font, 0, 0, 0);
    return label;
}

static uint64_t mg_num_float(float value)
{
    uint64_t NSNumber = r_class("NSNumber");
    if (!r_is_objc_ptr(NSNumber)) return 0;
    return r_msg2_main_raw(NSNumber, "numberWithFloat:", &value, sizeof(value),
                           NULL, 0, NULL, 0, NULL, 0);
}

static uint64_t mg_value_point(double x, double y)
{
    uint64_t NSValue = r_class("NSValue");
    if (!r_is_objc_ptr(NSValue)) return 0;
    double pt[2] = { x, y };
    return r_msg2_main_raw(NSValue, "valueWithCGPoint:", pt, sizeof(pt),
                           NULL, 0, NULL, 0, NULL, 0);
}

bool ch_mobilegoose_stop(void)
{
    uint64_t UIApplication = r_class("UIApplication");
    uint64_t app = r_is_objc_ptr(UIApplication)
        ? r_msg2_main(UIApplication, "sharedApplication", 0, 0, 0, 0) : 0;
    if (r_is_objc_ptr(app)) {
        uint64_t win = mg_assoc(app);
        if (r_is_objc_ptr(win)) {
            r_msg2_main(win, "setHidden:", 1, 0, 0, 0);
            r_msg2_main(win, "removeFromSuperview", 0, 0, 0, 0);
        }
        mg_set_assoc(app, 0);
    }
    ch_logf("[GOOSE] stopped");
    return true;
}

bool ch_mobilegoose_apply(double speed, double gooseSize)
{
    uint64_t UIApplication = r_class("UIApplication");
    uint64_t app = r_is_objc_ptr(UIApplication)
        ? r_msg2_main(UIApplication, "sharedApplication", 0, 0, 0, 0) : 0;
    uint64_t scene = r_is_objc_ptr(app) ? mg_scene(app) : 0;
    if (!r_is_objc_ptr(app) || !r_is_objc_ptr(scene)) {
        ch_logf("[GOOSE] SpringBoard window scene unavailable");
        return false;
    }
    if (!(speed >= 0.25 && speed <= 3.0)) speed = 1.0;
    if (!(gooseSize >= 24.0 && gooseSize <= 96.0)) gooseSize = 54.0;

    ch_mobilegoose_stop();

    CGRect screen = UIScreen.mainScreen.bounds;
    double sw = isfinite(screen.size.width) && screen.size.width >= 200.0 ? screen.size.width : 390.0;
    double sh = isfinite(screen.size.height) && screen.size.height >= 200.0 ? screen.size.height : 844.0;

    uint64_t UIWindow = r_class("UIWindow");
    uint64_t winAlloc = r_is_objc_ptr(UIWindow) ? r_msg2_main(UIWindow, "alloc", 0, 0, 0, 0) : 0;
    uint64_t win = r_is_objc_ptr(winAlloc) ? r_msg2_main(winAlloc, "initWithWindowScene:", scene, 0, 0, 0) : 0;
    if (!r_is_objc_ptr(win)) return false;
    mg_set_rect(win, "setFrame:", 0.0, 0.0, sw, sh);
    mg_set_double(win, "setWindowLevel:", 1000010.0);
    r_msg2_main(win, "setOpaque:", 0, 0, 0, 0);
    r_msg2_main(win, "setUserInteractionEnabled:", 0, 0, 0, 0);
    uint64_t clear = mg_color(0.0, 0.0, 0.0, 0.0);
    if (r_is_objc_ptr(clear)) r_msg2_main(win, "setBackgroundColor:", clear, 0, 0, 0);

    uint64_t UIViewController = r_class("UIViewController");
    uint64_t vcAlloc = r_is_objc_ptr(UIViewController) ? r_msg2_main(UIViewController, "alloc", 0, 0, 0, 0) : 0;
    uint64_t vc = r_is_objc_ptr(vcAlloc) ? r_msg2_main(vcAlloc, "init", 0, 0, 0, 0) : 0;
    uint64_t UIView = r_class("UIView");
    uint64_t rootAlloc = r_is_objc_ptr(UIView) ? r_msg2_main(UIView, "alloc", 0, 0, 0, 0) : 0;
    double rootRect[4] = { 0.0, 0.0, sw, sh };
    uint64_t root = r_is_objc_ptr(rootAlloc)
        ? r_msg2_main_raw(rootAlloc, "initWithFrame:", rootRect, sizeof(rootRect),
                          NULL, 0, NULL, 0, NULL, 0) : 0;
    if (!r_is_objc_ptr(vc) || !r_is_objc_ptr(root)) {
        r_msg2_main(win, "setHidden:", 1, 0, 0, 0);
        return false;
    }
    if (r_is_objc_ptr(clear)) r_msg2_main(root, "setBackgroundColor:", clear, 0, 0, 0);
    r_msg2_main(root, "setUserInteractionEnabled:", 0, 0, 0, 0);
    r_msg2_main(vc, "setView:", root, 0, 0, 0);
    r_msg2_main(win, "setRootViewController:", vc, 0, 0, 0);

    double boxW = gooseSize * 2.2 + 46.0;
    double boxH = gooseSize * 1.7 + 30.0;
    uint64_t container = r_msg2_main(UIView, "new", 0, 0, 0, 0);
    if (!r_is_objc_ptr(container)) return false;
    mg_set_rect(container, "setFrame:", 0.0, 0.0, boxW, boxH);
    if (r_is_objc_ptr(clear)) r_msg2_main(container, "setBackgroundColor:", clear, 0, 0, 0);
    r_msg2_main(container, "setUserInteractionEnabled:", 0, 0, 0, 0);

    uint64_t white = mg_color(1.0, 1.0, 1.0, 1.0);
    uint64_t goose = mg_label("\xF0\x9F\xAA\xBF", gooseSize, white);
    if (!r_is_objc_ptr(goose)) return false;
    mg_set_rect(goose, "setFrame:", 0.0, 24.0, boxW, gooseSize * 1.25);
    r_msg2_main(container, "addSubview:", goose, 0, 0, 0);

    uint64_t bubble = mg_label("HONK!", gooseSize * 0.34, mg_color(0.12, 0.05, 0.18, 1.0));
    if (r_is_objc_ptr(bubble)) {
        mg_set_rect(bubble, "setFrame:", (boxW - 96.0) / 2.0, 0.0, 96.0, 30.0);
        uint64_t bubbleBg = mg_color(1.0, 0.78, 0.32, 0.96);
        if (r_is_objc_ptr(bubbleBg)) r_msg2_main(bubble, "setBackgroundColor:", bubbleBg, 0, 0, 0);
        r_msg2_main(bubble, "setClipsToBounds:", 1, 0, 0, 0);
        uint64_t bubbleLayer = r_msg2_main(bubble, "layer", 0, 0, 0, 0);
        if (r_is_objc_ptr(bubbleLayer)) {
            mg_set_double(bubbleLayer, "setCornerRadius:", 15.0);
            mg_set_float(bubbleLayer, "setOpacity:", 0.0);
        }
        r_msg2_main(container, "addSubview:", bubble, 0, 0, 0);
    }
    r_msg2_main(root, "addSubview:", container, 0, 0, 0);

    // Generate a closed random walking loop around the screen.
    int waypoints = 7;
    double pts[10][2] = {{0}};
    double marginX = 42.0, marginTop = 70.0, marginBottom = 54.0;
    pts[0][0] = sw * 0.5;
    pts[0][1] = sh - marginBottom - boxH * 0.5;
    for (int i = 1; i < waypoints; i++) {
        double x = marginX + (double)arc4random_uniform((uint32_t)fmax(2.0, sw - marginX * 2.0));
        double y = marginTop + (double)arc4random_uniform((uint32_t)fmax(2.0, sh - marginTop - marginBottom));
        pts[i][0] = x;
        pts[i][1] = y;
    }
    pts[waypoints][0] = pts[0][0];
    pts[waypoints][1] = pts[0][1];

    uint64_t values = r_msg2_main(r_class("NSMutableArray"), "array", 0, 0, 0, 0);
    if (r_is_objc_ptr(values)) {
        for (int i = 0; i <= waypoints; i++) {
            uint64_t val = mg_value_point(pts[i][0], pts[i][1]);
            if (r_is_objc_ptr(val)) r_msg2_main(values, "addObject:", val, 0, 0, 0);
        }
    }

    uint64_t containerLayer = r_msg2_main(container, "layer", 0, 0, 0, 0);
    if (r_is_objc_ptr(containerLayer)) {
        double start[2] = { pts[0][0], pts[0][1] };
        r_msg2_main_raw(containerLayer, "setPosition:", start, sizeof(start),
                        NULL, 0, NULL, 0, NULL, 0);
        uint64_t CAKeyframeAnimation = r_class("CAKeyframeAnimation");
        uint64_t pathKey = r_nsstr_retained("position");
        uint64_t anim = (r_is_objc_ptr(CAKeyframeAnimation) && r_is_objc_ptr(pathKey))
            ? r_msg2_main(CAKeyframeAnimation, "animationWithKeyPath:", pathKey, 0, 0, 0) : 0;
        if (r_is_objc_ptr(pathKey)) r_msg2_main(pathKey, "release", 0, 0, 0, 0);
        if (r_is_objc_ptr(anim) && r_is_objc_ptr(values)) {
            r_msg2_main(anim, "setValues:", values, 0, 0, 0);
            double duration = 16.0 / speed;
            r_msg2_main_raw(anim, "setDuration:", &duration, sizeof(duration),
                            NULL, 0, NULL, 0, NULL, 0);
            mg_set_float(anim, "setRepeatCount:", HUGE_VALF);
            uint64_t linear = r_nsstr_retained("linear");
            if (r_is_objc_ptr(linear)) {
                r_msg2_main(anim, "setCalculationMode:", linear, 0, 0, 0);
                r_msg2_main(linear, "release", 0, 0, 0, 0);
            }
            uint64_t walkKey = r_nsstr_retained("laraGooseWalk");
            if (r_is_objc_ptr(walkKey)) {
                r_msg2_main(containerLayer, "addAnimation:forKey:", anim, walkKey, 0, 0);
                r_msg2_main(walkKey, "release", 0, 0, 0, 0);
            }
        }
    }

    if (r_is_objc_ptr(bubble)) {
        uint64_t bubbleLayer = r_msg2_main(bubble, "layer", 0, 0, 0, 0);
        uint64_t CAKeyframeAnimation = r_class("CAKeyframeAnimation");
        uint64_t key = r_nsstr_retained("opacity");
        uint64_t anim = (r_is_objc_ptr(CAKeyframeAnimation) && r_is_objc_ptr(key))
            ? r_msg2_main(CAKeyframeAnimation, "animationWithKeyPath:", key, 0, 0, 0) : 0;
        if (r_is_objc_ptr(key)) r_msg2_main(key, "release", 0, 0, 0, 0);
        if (r_is_objc_ptr(anim) && r_is_objc_ptr(bubbleLayer)) {
            float opacityValues[7] = { 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.0f, 0.0f };
            float keyTimes[7] = { 0.0f, 0.12f, 0.16f, 0.54f, 0.72f, 0.78f, 1.0f };
            uint64_t vals = r_msg2_main(r_class("NSMutableArray"), "array", 0, 0, 0, 0);
            uint64_t times = r_msg2_main(r_class("NSMutableArray"), "array", 0, 0, 0, 0);
            for (int i = 0; i < 7; i++) {
                uint64_t v = mg_num_float(opacityValues[i]);
                uint64_t t = mg_num_float(keyTimes[i]);
                if (r_is_objc_ptr(v)) r_msg2_main(vals, "addObject:", v, 0, 0, 0);
                if (r_is_objc_ptr(t)) r_msg2_main(times, "addObject:", t, 0, 0, 0);
            }
            if (r_is_objc_ptr(vals)) r_msg2_main(anim, "setValues:", vals, 0, 0, 0);
            if (r_is_objc_ptr(times)) r_msg2_main(anim, "setKeyTimes:", times, 0, 0, 0);
            double duration = 4.4 / speed;
            r_msg2_main_raw(anim, "setDuration:", &duration, sizeof(duration),
                            NULL, 0, NULL, 0, NULL, 0);
            mg_set_float(anim, "setRepeatCount:", HUGE_VALF);
            uint64_t linear = r_nsstr_retained("linear");
            if (r_is_objc_ptr(linear)) {
                r_msg2_main(anim, "setCalculationMode:", linear, 0, 0, 0);
                r_msg2_main(linear, "release", 0, 0, 0, 0);
            }
            uint64_t honkKey = r_nsstr_retained("laraGooseHonk");
            if (r_is_objc_ptr(honkKey)) {
                r_msg2_main(bubbleLayer, "addAnimation:forKey:", anim, honkKey, 0, 0);
                r_msg2_main(honkKey, "release", 0, 0, 0, 0);
            }
        }
    }

    r_msg2_main(win, "setHidden:", 0, 0, 0, 0);
    mg_set_assoc(app, win);
    ch_logf("[GOOSE] MobileGoose overlay created screen=%.0fx%.0f speed=%.2f size=%.0f",
            sw, sh, speed, gooseSize);
    return true;
}
