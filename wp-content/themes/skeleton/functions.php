<?php

if (!defined("ABSPATH")) {
  exit;
}

define("SKELETON_VERSION", "1.0.0");

function skeleton_assets()
{
  wp_enqueue_style(
    "skeleton-style",
    get_stylesheet_directory_uri() . "/assets/style.css",
    [],
    SKELETON_VERSION
  );
}
add_action("wp_enqueue_scripts", "skeleton_assets");

function skeleton_theme_support()
{
  add_theme_support("wp-block-styles");
  add_theme_support("align-wide");
  add_theme_support("responsive-embeds");
  add_theme_support("woocommerce");
  add_theme_support("title-tag");
  add_theme_support("html5", [
    "search-form",
    "comment-form",
    "comment-list",
    "gallery",
    "caption",
  ]);
  add_theme_support("post-thumbnails");
}
add_action("after_setup_theme", "skeleton_theme_support");
