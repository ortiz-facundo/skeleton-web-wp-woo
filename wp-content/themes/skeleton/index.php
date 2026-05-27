<!DOCTYPE html>
<html <?php language_attributes(); ?>>
<head>
  <meta charset="<?php bloginfo("charset"); ?>">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <?php wp_head(); ?>
</head>
<body <?php body_class("antialiased"); ?>>
  <?php wp_body_open(); ?>

  <header class="bg-white shadow">
    <div class="mx-auto max-w-7xl px-4 py-6">
      <h1 class="text-3xl font-bold text-gray-900">
        <a href="<?php echo esc_url(home_url("/")); ?>">
          <?php bloginfo("name"); ?>
        </a>
      </h1>
    </div>
  </header>

  <main class="mx-auto max-w-7xl px-4 py-8">
    <?php
    if (have_posts()) :
      while (have_posts()) : the_post();
        the_content();
      endwhile;
    else :
      echo "<p>No content found.</p>";
    endif;
    ?>
  </main>

  <footer class="bg-gray-50 border-t mt-12">
    <div class="mx-auto max-w-7xl px-4 py-6 text-center text-sm text-gray-500">
      &copy; <?php echo date("Y"); ?> <?php bloginfo("name"); ?>
    </div>
  </footer>

  <?php wp_footer(); ?>
</body>
</html>
