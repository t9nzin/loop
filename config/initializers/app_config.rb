# Application configuration
Rails.application.config.app_settings = {
  contact_email: ENV.fetch('CONTACT_EMAIL', 'tenzin.migmarr@gmail.com'),
  app_name: 'loop',
  genres: ['Action', 'Adventure', 'Comedy', 'Drama', 'Fantasy', 'Horror', 'Mystery', 'Romance', 'Sci-Fi', 'Slice of Life', 'Sports', 'Supernatural', 'Suspense']
}
