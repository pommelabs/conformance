#!/usr/bin/env python3
"""Converts an Interface Builder 3 archive xib (<archive type=
"com.apple.InterfaceBuilder3.CocoaTouch.XIB">, Xcode 3's format) to the
document format current Xcode reads (<document ...>), for the views,
controls and connections the iPhone 3.0 Cookbook's xibs use.

Usage: legacy-xib.py IN.xib OUT.xib
Exits 2, naming the class, on an object it doesn't know.
"""
import base64
import re
import sys
import xml.etree.ElementTree as ET
from xml.sax.saxutils import quoteattr

src = ET.parse(sys.argv[1]).getroot()
if src.tag != "archive":
    sys.exit(f"{sys.argv[1]}: not an IB3 archive xib")

ids = {}
for o in src.iter():
    if "id" in o.attrib:
        ids[o.attrib["id"]] = o


def deref(o):
    while o is not None and o.tag == "reference" and "ref" in o.attrib:
        o = ids.get(o.attrib["ref"])
    return o


def key(o, k):
    for c in o:
        if c.attrib.get("key") == k:
            return deref(c)
    return None


def val(o, k, default=None):
    c = key(o, k)
    if c is None:
        return default
    if c.tag == "bool":
        return c.text == "YES"
    if c.tag in ("int",):
        return int(c.text)
    if c.tag in ("float", "double", "real"):
        return float(c.text)
    if c.tag == "string":
        if c.attrib.get("type") == "base64-UTF8":
            return b64(c.text or "").decode("utf-8", "replace")
        return c.text or ""
    if c.tag == "nil":
        return None
    return c


def b64(s):
    s = "".join(s.split())
    if len(s) % 4 == 1:  # IB writes unpadded base64 with a stray last digit
        s = s[:-1]
    return base64.b64decode(s + "=" * (-len(s) % 4))


def num(x):
    x = float(x)
    return str(int(x)) if x == int(x) else repr(x)


def items(o):
    """The elements of an NSArray/NSMutableArray object."""
    return [deref(c) for c in o if c.attrib.get("key") != "EncodedWithXMLCoder" and c.tag != "bool"]


# Custom classes and the objects' record IDs.
custom = {}
props = key(key(src.find("data"), "IBDocument.Objects"), "flattenedProperties")
record_id = {}
for rec in items(key(key(key(src.find("data"), "IBDocument.Objects"), "objectRecords"), "orderedObjects")):
    obj = key(rec, "object")
    if obj is not None and "id" in obj.attrib:
        record_id[obj.attrib["id"]] = val(rec, "objectID")
if props is not None:
    ks = [c.text for c in items(key(props, "dict.sortedKeys"))]
    vs = [c.text if c.tag == "string" else None for c in items(key(props, "dict.values"))]
    for k, v in zip(ks, vs):
        if k.endswith(".CustomClassName"):
            custom[k.split(".")[0]] = v


def new_id(o):
    if o.attrib.get("class") == "IBProxyObject":
        return {"IBFilesOwner": "-1", "IBFirstResponder": "-2"}[val(o, "IBProxiedObjectIdentifier")]
    return f"cb-{record_id.get(o.attrib.get('id'), o.attrib.get('id'))}"


def custom_class(o):
    rid = record_id.get(o.attrib.get("id"))
    return custom.get(str(rid)) if rid is not None else None


CONTENT_MODES = ["scaleToFill", "scaleAspectFit", "scaleAspectFill", "redraw", "center", "top",
                 "bottom", "left", "right", "topLeft", "topRight", "bottomLeft", "bottomRight"]
ALIGN = ["left", "center", "right", "justified", "natural"]
LINE_BREAK = ["wordWrap", "characterWrap", "clip", "headTruncation", "tailTruncation", "middleTruncation"]
BASELINE = ["alignBaselines", "alignCenters", "none"]
H_ALIGN = ["center", "left", "right", "fill"]
V_ALIGN = ["center", "top", "bottom", "fill"]
BUTTON_TYPES = ["custom", "roundedRect", "detailDisclosure", "infoLight", "infoDark", "contactAdd"]
BORDER = ["none", "line", "bezel", "roundedRect"]
KEYBOARD = ["default", "alphabet", "numbersAndPunctuation", "URL", "numberPad", "phonePad",
            "namePhonePad", "emailAddress"]
RETURN_KEY = ["default", "go", "google", "join", "next", "route", "search", "send", "yahoo", "done",
              "emergencyCall"]
AUTOCAP = ["none", "words", "sentences", "allCharacters"]
AUTOCORRECT = ["default", "no", "yes"]
ACTIVITY = ["whiteLarge", "white", "gray"]
EVENTS = {1: "touchDown", 2: "touchDownRepeat", 4: "touchDragInside", 8: "touchDragOutside",
          16: "touchDragEnter", 32: "touchDragExit", 64: "touchUpInside", 128: "touchUpOutside",
          256: "touchCancel", 4096: "valueChanged", 65536: "editingDidBegin",
          131072: "editingChanged", 262144: "editingDidEnd", 524288: "editingDidEndOnExit"}


def color(c, k):
    if c is None or c.tag == "nil":
        return None
    space = val(c, "NSColorSpace")
    if space in (1, 2):
        parts = [float(x) for x in b64(key(c, "NSRGB").text).rstrip(b"\0").split()]
        r, g, b = parts[:3]
        a = parts[3] if len(parts) > 3 else 1.0
        cs = "calibratedRGB" if space == 1 else "deviceRGB"
        return f'<color key="{k}" red="{num(r)}" green="{num(g)}" blue="{num(b)}" alpha="{num(a)}" colorSpace="{cs}"/>'
    if space in (3, 4):
        parts = [float(x) for x in b64(key(c, "NSWhite").text).rstrip(b"\0").split()]
        w = parts[0]
        a = parts[1] if len(parts) > 1 else 1.0
        cs = "calibratedWhite" if space == 3 else "deviceWhite"
        return f'<color key="{k}" white="{num(w)}" alpha="{num(a)}" colorSpace="{cs}"/>'
    if space == 6:  # a catalog colour, such as clearColor
        name = val(c, "NSColorName")
        inner = key(c, "NSColor")
        if name == "clearColor" or inner is None:
            return f'<color key="{k}" white="0.0" alpha="0.0" colorSpace="calibratedWhite"/>'
        return color(inner, k)
    raise ValueError(f"colour space {space}")


def font(f):
    if f is None:
        return None
    name = val(f, "NSName")
    size = num(val(f, "NSSize"))
    if name == "Helvetica":
        return f'<fontDescription key="fontDescription" name="Helvetica" family="Helvetica" pointSize="{size}"/>'
    if name == "Helvetica-Bold" and False:
        pass
    family = re.sub(r"-.*", "", name)
    family = {"TimesNewRomanPS": "Times New Roman", "CourierNewPS": "Courier New",
              "AmericanTypewriter": "American Typewriter", "MarkerFelt": "Marker Felt",
              "ArialMT": "Arial", "Arial": "Arial", "TrebuchetMS": "Trebuchet MS",
              "Verdana": "Verdana", "Georgia": "Georgia", "Helvetica": "Helvetica",
              "Courier": "Courier", "Zapfino": "Zapfino"}.get(family, family)
    return f'<fontDescription key="fontDescription" name={quoteattr(name)} family={quoteattr(family)} pointSize="{size}"/>'


def frame(o):
    f = val(o, "NSFrame")
    if f:
        x, y, w, h = [float(n) for n in re.findall(r"-?[\d.]+(?:e[+-]?\d+)?", f)]
    else:
        s = val(o, "NSFrameSize") or "{0, 0}"
        w, h = [float(n) for n in re.findall(r"-?[\d.]+(?:e[+-]?\d+)?", s)]
        x = y = 0.0
    return f'<rect key="frame" x="{num(x)}" y="{num(y)}" width="{num(w)}" height="{num(h)}"/>'


def autoresizing(flags):
    m = flags & 63
    names = [(1, "flexibleMinX"), (2, "widthSizable"), (4, "flexibleMaxX"),
             (8, "flexibleMinY"), (16, "heightSizable"), (32, "flexibleMaxY")]
    attrs = " ".join(f'{n}="YES"' for bit, n in names if m & bit)
    return f'<autoresizingMask key="autoresizingMask"{" " + attrs if attrs else ""}/>'


TAGS = {"IBUIView": "view", "IBUIImageView": "imageView", "IBUILabel": "label",
        "IBUISwitch": "switch", "IBUIButton": "button", "IBUITextField": "textField",
        "IBUITextView": "textView", "IBUIPageControl": "pageControl",
        "IBUIActivityIndicatorView": "activityIndicatorView", "IBUIScrollView": "scrollView"}
images = set()
connections = {}  # source id -> [xml]


def view(o, depth, top=False):
    cls = o.attrib["class"]
    tag = TAGS.get(cls)
    if tag is None:
        raise KeyError(cls)
    flags = val(o, "NSvFlags", 0)
    a = {}
    cc = custom_class(o)
    if cc:
        a["customClass"] = cc
    if val(o, "IBUIOpaque") is False:
        a["opaque"] = "NO"
    if val(o, "IBUIClipsSubviews"):
        a["clipsSubviews"] = "YES"
    if val(o, "IBUIMultipleTouchEnabled"):
        a["multipleTouchEnabled"] = "YES"
    if val(o, "IBUIUserInteractionEnabled") is False:
        a["userInteractionEnabled"] = "NO"
    if val(o, "IBUIAlpha") is not None:
        a["alpha"] = num(val(o, "IBUIAlpha"))
    if flags & 0x80000000:
        a["hidden"] = "YES"
    if not flags & 256:
        a["autoresizesSubviews"] = "NO"
    if val(o, "IBUIClearsContextBeforeDrawing") is False:
        a["clearsContextBeforeDrawing"] = "NO"
    a["contentMode"] = CONTENT_MODES[val(o, "IBUIContentMode", 0)]
    if val(o, "IBUITag"):
        a["tag"] = str(val(o, "IBUITag"))
    body = []
    if cls in ("IBUISwitch", "IBUIButton", "IBUITextField", "IBUIPageControl"):
        a["contentHorizontalAlignment"] = H_ALIGN[val(o, "IBUIContentHorizontalAlignment", 0)]
        a["contentVerticalAlignment"] = V_ALIGN[val(o, "IBUIContentVerticalAlignment", 0)]
        if val(o, "IBUIEnabled") is False:
            a["enabled"] = "NO"
    if cls == "IBUIImageView":
        img = key(o, "IBUIImage")
        if img is not None:
            name = val(img, "NSResourceName")
            a["image"] = name
            images.add(name)
    elif cls == "IBUILabel":
        a["text"] = val(o, "IBUIText", "") or ""
        a["textAlignment"] = ALIGN[val(o, "IBUITextAlignment", 0)]
        a["lineBreakMode"] = LINE_BREAK[val(o, "IBUILineBreakMode", 4)]
        a["baselineAdjustment"] = BASELINE[val(o, "IBUIBaselineAdjustment", 0)]
        if val(o, "IBUINumberOfLines") is not None:
            a["numberOfLines"] = str(val(o, "IBUINumberOfLines"))
        a["adjustsFontSizeToFit"] = "YES" if val(o, "IBUIAdjustsFontSizeToFit", True) else "NO"
        a["minimumFontSize"] = num(val(o, "IBUIMinimumFontSize", 10))
        body.append(font(key(o, "IBUIFont")) or '<fontDescription key="fontDescription" name="Helvetica" family="Helvetica" pointSize="17"/>')
        body.append(color(key(o, "IBUITextColor"), "textColor") or '<nil key="textColor"/>')
        body.append(color(key(o, "IBUIHighlightedColor"), "highlightedColor") or '<nil key="highlightedColor"/>')
    elif cls == "IBUISwitch":
        a["on"] = "YES" if val(o, "IBUIOn") else "NO"
    elif cls == "IBUIButton":
        a["buttonType"] = BUTTON_TYPES[val(o, "IBUIButtonType", 0)]
        f = font(key(o, "IBUIFont"))
        if f:
            body.append(f)
        state = []
        title = val(o, "IBUINormalTitle")
        if title:
            state.append(f"title={quoteattr(title)}")
        img = key(o, "IBUINormalImage")
        if img is not None:
            name = val(img, "NSResourceName")
            images.add(name)
            state.append(f"image={quoteattr(name)}")
        tc = color(key(o, "IBUINormalTitleColor"), "titleColor")
        inner = f"\n{'    ' * (depth + 2)}{tc}\n{'    ' * (depth + 1)}" if tc else ""
        body.append(f'<state key="normal" {" ".join(state)}>{inner}</state>' if inner else f'<state key="normal" {" ".join(state)}/>')
        hl = val(o, "IBUIHighlightedTitle")
        if hl:
            body.append(f'<state key="highlighted" title={quoteattr(hl)}/>')
    elif cls == "IBUITextField":
        a["text"] = val(o, "IBUIText", "") or ""
        if val(o, "IBUIPlaceholder"):
            a["placeholder"] = val(o, "IBUIPlaceholder")
        a["borderStyle"] = BORDER[val(o, "IBUIBorderStyle", 0)]
        a["textAlignment"] = ALIGN[val(o, "IBUITextAlignment", 0)]
        a["minimumFontSize"] = num(val(o, "IBUIMinimumFontSize", 17))
        a["clearButtonMode"] = ["never", "whileEditing", "unlessEditing", "always"][val(o, "IBUIClearButtonMode", 0)]
        body.append(font(key(o, "IBUIFont")) or '<fontDescription key="fontDescription" name="Helvetica" family="Helvetica" pointSize="12"/>')
        body.append(color(key(o, "IBUITextColor"), "textColor") or '<nil key="textColor"/>')
        body.append(traits(o))
    elif cls == "IBUITextView":
        a["text"] = val(o, "IBUIText", "") or ""
        if val(o, "IBUIEditable") is False:
            a["editable"] = "NO"
        a["textAlignment"] = ALIGN[val(o, "IBUITextAlignment", 0)]
        body.append(font(key(o, "IBUIFont")) or '<fontDescription key="fontDescription" name="Helvetica" family="Helvetica" pointSize="12"/>')
        body.append(color(key(o, "IBUITextColor"), "textColor") or '<nil key="textColor"/>')
        body.append(traits(o))
    elif cls == "IBUIPageControl":
        a["numberOfPages"] = str(val(o, "IBNumberOfPages", val(o, "IBUINumberOfPages", 3)))
        if val(o, "IBUICurrentPage") is not None:
            a["currentPage"] = str(val(o, "IBUICurrentPage"))
    elif cls == "IBUIActivityIndicatorView":
        a["style"] = ACTIVITY[val(o, "IBUIActivityIndicatorViewStyle", 0)]
        if val(o, "IBUIAnimating"):
            a["animating"] = "YES"
        # Current xibs write hidesWhenStopped only when it's on, its default.
        if val(o, "IBUIHidesWhenStopped") is not False:
            a["hidesWhenStopped"] = "YES"
    a["id"] = new_id(o)
    pad = "    " * depth
    lines = [f"{pad}<{tag} " + " ".join(f"{k}={quoteattr(v)}" for k, v in a.items()) + ">"]
    lines.append(f"{pad}    {frame(o)}")
    lines.append(f"{pad}    {autoresizing(flags)}")
    subs = key(o, "NSSubviews")
    if subs is not None:
        lines.append(f"{pad}    <subviews>")
        for s in items(subs):
            lines.extend(view(s, depth + 2))
        lines.append(f"{pad}    </subviews>")
    bg = color(key(o, "IBUIBackgroundColor"), "backgroundColor")
    if bg:
        lines.append(f"{pad}    {bg}")
    for b in body:
        lines.append(f"{pad}    {b}")
    conns = connections.get(o.attrib.get("id"))
    if conns:
        lines.append(f"{pad}    <connections>")
        lines.extend(f"{pad}        {c}" for c in conns)
        lines.append(f"{pad}    </connections>")
    if top:
        lines.append(f'{pad}    <freeformSimulatedSizeMetrics key="simulatedDestinationMetrics"/>')
        lines.append(f'{pad}    <point key="canvasLocation" x="0.0" y="0.0"/>')
    lines.append(f"{pad}</{tag}>")
    return lines


def traits(o):
    t = key(o, "IBUITextInputTraits")
    if t is None:
        return '<textInputTraits key="textInputTraits"/>'
    a = {}
    if val(t, "IBUIAutocapitalizationType") is not None:
        a["autocapitalizationType"] = AUTOCAP[val(t, "IBUIAutocapitalizationType")]
    if val(t, "IBUIAutocorrectionType") is not None:
        a["autocorrectionType"] = AUTOCORRECT[val(t, "IBUIAutocorrectionType")]
    if val(t, "IBUIKeyboardType") is not None:
        a["keyboardType"] = KEYBOARD[val(t, "IBUIKeyboardType")]
    if val(t, "IBUIReturnKeyType") is not None:
        a["returnKeyType"] = RETURN_KEY[val(t, "IBUIReturnKeyType")]
    if val(t, "IBUISecureTextEntry"):
        a["secureTextEntry"] = "YES"
    attrs = "".join(f" {k}={quoteattr(v)}" for k, v in a.items())
    return f'<textInputTraits key="textInputTraits"{attrs}/>'


data = src.find("data")
objects = key(data, "IBDocument.Objects")
n = 0
for rec in items(key(objects, "connectionRecords")):
    c = key(rec, "connection")
    s, d = deref(key(c, "source")), deref(key(c, "destination"))
    label = val(c, "label")
    n += 1
    cid = f"cb-c{n}"
    if c.attrib["class"] == "IBCocoaTouchOutletConnection":
        connections.setdefault(s.attrib["id"], []).append(
            f'<outlet property={quoteattr(label)} destination="{new_id(d)}" id="{cid}"/>')
    elif c.attrib["class"] == "IBCocoaTouchEventConnection":
        ev = EVENTS[1 << (val(c, "IBEventType") - 1)]
        dest = new_id(d)
        connections.setdefault(s.attrib["id"], []).append(
            f'<action selector={quoteattr(label)} destination="{dest}" eventType="{ev}" id="{cid}"/>')
    else:
        raise KeyError(c.attrib["class"])

out = []
for o in items(key(data, "IBDocument.RootObjects")):
    cls = o.attrib["class"]
    if cls == "IBProxyObject":
        ident = val(o, "IBProxiedObjectIdentifier")
        if ident == "IBFilesOwner":
            cc = custom_class(o) or "NSObject"
            conns = connections.get(o.attrib["id"])
            if conns:
                out.append(f'        <placeholder placeholderIdentifier="IBFilesOwner" id="-1" userLabel="File\'s Owner" customClass="{cc}">')
                out.append("            <connections>")
                out.extend(f"                {c}" for c in conns)
                out.append("            </connections>")
                out.append("        </placeholder>")
            else:
                out.append(f'        <placeholder placeholderIdentifier="IBFilesOwner" id="-1" userLabel="File\'s Owner" customClass="{cc}"/>')
        elif ident == "IBFirstResponder":
            out.append('        <placeholder placeholderIdentifier="IBFirstResponder" id="-2" customClass="UIResponder"/>')
        else:
            raise KeyError(f"proxy {ident}")
    else:
        out.extend(view(o, 2, top=True))

import os, struct
def png_size(name):
    p = os.path.join(os.path.dirname(os.path.abspath(sys.argv[1])), name)
    d = open(p, "rb").read(24)
    return struct.unpack(">II", d[16:24])
res = "".join(f'\n        <image name={quoteattr(i)} width="{png_size(i)[0]}" height="{png_size(i)[1]}"/>' for i in sorted(images))
xml = f'''<?xml version="1.0" encoding="UTF-8"?>
<document type="com.apple.InterfaceBuilder3.CocoaTouch.XIB" version="3.0" toolsVersion="23504" targetRuntime="iOS.CocoaTouch" propertyAccessControl="none" colorMatched="YES">
    <device id="retina6_12" orientation="portrait" appearance="light"/>
    <dependencies>
        <deployment identifier="iOS"/>
        <plugIn identifier="com.apple.InterfaceBuilder.IBCocoaTouchPlugin" version="23506"/>
        <capability name="documents saved in the Xcode 8 format" minToolsVersion="8.0"/>
    </dependencies>
    <objects>
{chr(10).join(out)}
    </objects>{f"{chr(10)}    <resources>{res}{chr(10)}    </resources>" if images else ""}
</document>
'''
open(sys.argv[2], "w").write(xml)
