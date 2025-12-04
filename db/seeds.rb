# TODO: remove this file later

Movie.find_or_create_by!(title: "The Shawshank Redemption") do |movie|
  movie.release_year = 1994
  movie.genre = "Drama"
  movie.description = "Two imprisoned men bond over a number of years, finding solace and eventual redemption through acts of common decency."
  movie.cover_url = "https://m.media-amazon.com/images/M/MV5BMDAyY2FhYjctNDc5OS00MDNlLThiMGUtY2UxYWVkNGY2ZjljXkEyXkFqcGc@._V1_FMjpg_UX1000_.jpg"
end

Movie.find_or_create_by!(title: "The Godfather") do |movie|
  movie.release_year = 1972
  movie.genre = "Crime"
  movie.description = "The aging patriarch of an organized crime dynasty transfers control of his clandestine empire to his reluctant son."
  movie.cover_url = "https://m.media-amazon.com/images/M/MV5BNGEwYjgwOGQtYjg5ZS00Njc1LTk2ZGEtM2QwZWQ2NjdhZTE5XkEyXkFqcGc@._V1_.jpg"
end

Movie.find_or_create_by!(title: "The Dark Knight") do |movie|
  movie.release_year = 2008
  movie.genre = "Action"
  movie.description = "When the menace known as the Joker emerges, Batman must accept one of the greatest psychological and physical tests of his ability to fight injustice."
  movie.cover_url = "https://m.media-amazon.com/images/M/MV5BMTMxNTMwODM0NF5BMl5BanBnXkFtZTcwODAyMTk2Mw@@._V1_FMjpg_UX1000_.jpg"
end

Movie.find_or_create_by!(title: "Inception") do |movie|
  movie.release_year = 2010
  movie.genre = "Sci-Fi"
  movie.description = "A thief who steals corporate secrets through dream-sharing technology is given the inverse task of planting an idea into a CEO's mind."
  movie.cover_url = "https://m.media-amazon.com/images/M/MV5BMjAxMzY3NjcxNF5BMl5BanBnXkFtZTcwNTI5OTM0Mw@@._V1_FMjpg_UX1000_.jpg"
end

Movie.find_or_create_by!(title: "Pulp Fiction") do |movie|
  movie.release_year = 1994
  movie.genre = "Crime"
  movie.description = "The lives of two mob hitmen, a boxer, a gangster's wife, and a pair of diner bandits intertwine in four tales of violence and redemption."
  movie.cover_url = "https://m.media-amazon.com/images/M/MV5BYTViYTE3ZGQtNDBlMC00ZTAyLTkyODMtZGRiZDg0MjA2YThkXkEyXkFqcGc@._V1_QL75_UY281_CR2,0,190,281_.jpg"
end

Movie.find_or_create_by!(title: "Forrest Gump") do |movie|
  movie.release_year = 1994
  movie.genre = "Drama"
  movie.description = "The presidencies of Kennedy and Johnson, the Vietnam War, and other history unfold through the perspective of an Alabama man with an IQ of 75."
  movie.cover_url = "https://m.media-amazon.com/images/M/MV5BNDYwNzVjMTItZmU5YS00YjQ5LTljYjgtMjY2NDVmYWMyNWFmXkEyXkFqcGc@._V1_.jpg"
end

Movie.find_or_create_by!(title: "Fight Club") do |movie|
  movie.release_year = 1999
  movie.genre = "Drama"
  movie.description = "An insomniac office worker and a devil-may-care soap maker form an underground fight club that evolves into something much bigger."
  movie.cover_url = "https://m.media-amazon.com/images/M/MV5BOTgyOGQ1NDItNGU3Ny00MjU3LTg2YWEtNmEyYjBiMjI1Y2M5XkEyXkFqcGc@._V1_FMjpg_UX1000_.jpg"
end

Movie.find_or_create_by!(title: "The Lord of the Rings: The Return of the King") do |movie|
  movie.release_year = 2003
  movie.genre = "Fantasy"
  movie.description = "Gandalf and Aragorn lead the World of Men against Sauron's army to draw his gaze from Frodo and Sam as they approach Mount Doom with the One Ring."
  movie.cover_url = "https://m.media-amazon.com/images/M/MV5BMTZkMjBjNWMtZGI5OC00MGU0LTk4ZTItODg2NWM3NTVmNWQ4XkEyXkFqcGc@._V1_FMjpg_UX1000_.jpg"
end

Movie.find_or_create_by!(title: "The Matrix") do |movie|
  movie.release_year = 1999
  movie.genre = "Sci-Fi"
  movie.description = "A computer hacker learns from mysterious rebels about the true nature of his reality and his role in the war against its controllers."
  movie.cover_url = "https://m.media-amazon.com/images/M/MV5BN2NmN2VhMTQtMDNiOS00NDlhLTliMjgtODE2ZTY0ODQyNDRhXkEyXkFqcGc@._V1_.jpg"
end

Movie.find_or_create_by!(title: "Interstellar") do |movie|
  movie.release_year = 2014
  movie.genre = "Sci-Fi"
  movie.description = "A team of explorers travel through a wormhole in space in an attempt to ensure humanity's survival."
  movie.cover_url = "https://m.media-amazon.com/images/M/MV5BYzdjMDAxZGItMjI2My00ODA1LTlkNzItOWFjMDU5ZDJlYWY3XkEyXkFqcGc@._V1_.jpg"
end

Movie.find_or_create_by!(title: "Gladiator") do |movie|
  movie.release_year = 2000
  movie.genre = "Action"
  movie.description = "A former Roman General sets out to exact vengeance against the corrupt emperor who murdered his family and sent him into slavery."
  movie.cover_url = "https://m.media-amazon.com/images/M/MV5BYWQ4YmNjYjEtOWE1Zi00Y2U4LWI4NTAtMTU0MjkxNWQ1ZmJiXkEyXkFqcGc@._V1_FMjpg_UX1000_.jpg"
end

Movie.find_or_create_by!(title: "The Lion King") do |movie|
  movie.release_year = 1994
  movie.genre = "Animation"
  movie.description = "Lion prince Simba and his father are targeted by his bitter uncle, who wants to ascend the throne himself."
  movie.cover_url = "https://m.media-amazon.com/images/M/MV5BMjIwMjE1Nzc4NV5BMl5BanBnXkFtZTgwNDg4OTA1NzM@._V1_FMjpg_UX1000_.jpg"
end

Movie.find_or_create_by!(title: "The Avengers") do |movie|
  movie.release_year = 2012
  movie.genre = "Superhero"
  movie.description = "Earth's mightiest heroes must come together and learn to fight as a team to stop the mischievous Loki and his alien army from enslaving humanity."
  movie.cover_url = "https://m.media-amazon.com/images/M/MV5BNGE0YTVjNzUtNzJjOS00NGNlLTgxMzctZTY4YTE1Y2Y1ZTU4XkEyXkFqcGc@._V1_FMjpg_UX1000_.jpg"
end

# Fetch movies
shawshank = Movie.find_by(title: "The Shawshank Redemption")
godfather = Movie.find_by(title: "The Godfather")
dark_knight = Movie.find_by(title: "The Dark Knight")
inception = Movie.find_by(title: "Inception")
pulp_fiction = Movie.find_by(title: "Pulp Fiction")

# Example reviews
reviews = [
  { movie: shawshank, rating: 10.0, comment: "One of the best movies ever made!" },
  { movie: shawshank, rating: 9.5, comment: "Absolutely loved the story and characters." },
  { movie: godfather, rating: 9.8, comment: "Classic gangster movie, brilliant performances." },
  { movie: godfather, rating: 9.0, comment: "Timeless and iconic, a must-watch." },
  { movie: dark_knight, rating: 9.3, comment: "Heath Ledger's Joker is unforgettable." },
  { movie: dark_knight, rating: 9.1, comment: "Dark, intense, and thrilling." },
  { movie: inception, rating: 8.9, comment: "Mind-bending and visually stunning." },
  { movie: inception, rating: 9.0, comment: "A clever and exciting heist in dreams." },
  { movie: pulp_fiction, rating: 8.8, comment: "Unique storytelling and unforgettable dialogue." },
  { movie: pulp_fiction, rating: 9.2, comment: "Tarantino at his best!" }
]

# Create reviews
reviews.each do |attrs|
  Review.find_or_create_by!(
    movie: attrs[:movie],
    rating: attrs[:rating],
    comment: attrs[:comment]
  )
end
