/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 * SPDX-FileCopyrightText: 2025 elementary, Inc. (https://elementary.io)
 */

public class AppCenter.Screenshot : Granite.Bin {
    public string caption { get; set; }

    public string path {
        set {
            picture.file = File.new_for_path (value);
        }
    }

    private static Gee.HashMap<string, Gtk.CssProvider>? providers;
    private Gtk.Picture picture;
    private string? accent_color;

    class construct {
        set_css_name ("screenshot");
    }

    construct {
        picture = new Gtk.Picture () {
            content_fit = SCALE_DOWN,
            vexpand = true
        };

        var label = new Gtk.Label ("") {
            max_width_chars = 50,
            wrap = true
        };

        var box = new Gtk.Box (VERTICAL, 0) {
            halign = CENTER
        };
        box.append (label);
        box.append (picture);

        child = box;
        add_css_class (Granite.CssClass.CARD);

        bind_property ("caption", label, "label");

        // g_signal_connect_object () doesn't ref us into the process-lifetime Granite.Settings singleton
        Granite.Settings.get_default ().notify["prefers-color-scheme"].connect (update_accent_color);
    }

    public void set_branding (AppCenterCore.Package package) {
        accent_color = package.get_color_primary ();
        update_accent_color ();
    }

    private void update_accent_color () {
        if (accent_color == null) {
            /* We automatically use the accent color */
            return;
        }

        if (providers == null) {
            providers = new Gee.HashMap<string, Gtk.CssProvider> ();
        }

        var color_class = accent_color.replace ("#", "color-");
        css_classes = {Granite.CssClass.CARD, color_class};

        if (!providers.has_key (accent_color)) {
            var bg_rgba = Gdk.RGBA ();
            bg_rgba.parse (accent_color);

            var text_color = Granite.contrasting_foreground_color (bg_rgba).to_string ();

            string style = @"
                screenshot.$color_class {
                    background-color: $accent_color;
                    color: mix($accent_color, $text_color, 0.9);
                }
            ";

            var style_provider = new Gtk.CssProvider ();
            style_provider.load_from_string (style);

            providers[accent_color] = style_provider;
            Gtk.StyleContext.add_provider_for_display (
                Gdk.Display.get_default (),
                providers[accent_color],
                Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION
            );
        }
    }
}
