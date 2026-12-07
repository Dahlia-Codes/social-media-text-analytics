install.packages(c("usethis", "devtools", "pkgbuild", "remotes", "rlang", "cli", "fs", "lifecycle", "magrittr", "pkgload", "withr", "rstudioapi"))

# Load tuber package
install.packages("pak")
pak::pak("tuber@0.9.3")

library(tuber)
client_id="YOUR_CREDENTIAL_HERE"
client_secret="YOUR_CREDENTIAL_HERE"
yt_oauth(client_id, client_secret)

# Set working directory.
# setwd("<project folder>")  # set your working directory

# Get statistics of a video with ID IAcvWzBM4Lg
get_stats(video_id="IAcvWzBM4Lg")
# Views the results
View(get_stats(video_id="IAcvWzBM4Lg"))

# Get details about the video
View(get_video_details(video_id="IAcvWzBM4Lg"))

# Get comments on video and saves them to data frame called comments
comments <- get_all_comments(c(video_id="IAcvWzBM4Lg"))
# View first few rows of comments
View(comments)

# Save comments to a csv file in working directory
write.csv(comments, file='YouTubeVideoComments1.csv')

# Load the libraries into current session
library(tm)
library(SnowballC)
library(wordcloud)

# Create comments corpus
comments_corp=Corpus(VectorSource(comments$textOriginal))

# Text processing and create document-term matrix
comments_DTM=DocumentTermMatrix(comments_corp,control=list(removePunctuation=T,removeNumbers=T,stopwords=T))

# Displays first five terms in DTM
as.matrix(comments_DTM[,1:5])

# Create matrix of terms and frequency
comments_terms=colSums(as.matrix(comments_DTM))
comments_terms_matrix=as.matrix(comments_terms)
comments_terms_matrix

# Create word cloud
wordcloud(words=names(comments_terms), freq=comments_terms, vfont=c('serif', 'bold italic'), colors=1:nrow(comments_terms_matrix))

################################################################################################
# Use get_nrc_sentiment function to obtain the sentiment of video comments
################################################################################################
install.packages('syuzhet') # Install syuzhet package for sentiment analysis
library(syuzhet)

# Get raw sentiment scores for each comment
video_sentiment=get_nrc_sentiment(as.character(comments$textOriginal))
View(video_sentiment)

# Obtain transpose of data frame
video_sentimentDF=t(data.frame(video_sentiment))
View(video_sentimentDF)

# Calculate number of comments with each emotion >0
VideoCommentsEmotionsDFCount=data.frame(rownames(video_sentimentDF), rowSums(video_sentimentDF > 0))
View(VideoCommentsEmotionsDFCount)
rownames(VideoCommentsEmotionsDFCount)=NULL # Set row names to NULL
colnames(VideoCommentsEmotionsDFCount)=c('Emotion','Frequency') # Set column names to 'Emotion' and 'Frequency'
View(VideoCommentsEmotionsDFCount)

# Barplot of YouTube video comment sentiment
barplot(VideoCommentsEmotionsDFCount$Frequency,  names.arg = VideoCommentsEmotionsDFCount$Emotion, main="YouTube Video Comments Sentiment", xlab="Emotions", ylab="Frequency")

# Obtain a single sentiment score for each comment
# Positive values indicate positive sentiment and negative values indicate negative sentiment
VideoCommentPolarity=data.frame(as.character(comments$textOriginal),get_sentiment(as.character(comments$textOriginal)))
colnames(VideoCommentPolarity)=c('Comments','Polarity') # Set column name to "Polarity"
View(VideoCommentPolarity)
write.csv(VideoCommentPolarity, "VideoCommentPolarity.csv", row.names = FALSE)

library(tuber)
client_id="YOUR_CREDENTIAL_HERE"
client_secret="YOUR_CREDENTIAL_HERE"
yt_oauth(client_id, client_secret)

# Search Videos and save results in data frame called search_result

search_result <- yt_search(term = "Gen X", get_all=TRUE)

# Views the results
View(search_result)
write.csv(search_result, "SubjectSearch.csv", row.names = FALSE)

# Install tuber package
install.packages('tuber')

# Load tuber package
library(tuber)

# Set working directory
# setwd("<project folder>")  # set your working directory

client_id="YOUR_CREDENTIAL_HERE" # Enter within double quotes your own client ID
client_secret="YOUR_CREDENTIAL_HERE"   # Enter within double quotes your own client secret key
yt_oauth(client_id, client_secret)

###############################################################################################################
# Collect stats and video list on playlist of a YouTube channel
###############################################################################################################

# Package for drawing the plots
install.packages('ggplot2')
library(ggplot2)

# Package for arranging the plots in grids
install.packages('gridExtra')
library(gridExtra)

# dplyr package for converting character to number
install.packages('dplyr')
library(dplyr)

# Get channel statistics
chstat = get_channel_stats("UCYRcdzyGQ_zGxxKcqJDFhqw")
View(chstat)
write.csv(chstat, file='YouTubeChannelVideoStats.csv')

# Obtain  playlists of channel
playlists_ids <- get_playlists(filter=c(channel_id="UCYRcdzyGQ_zGxxKcqJDFhqw"))

# Get ID of one playlist
playlistid <- playlists_ids$items[[1]]$id
playlist_videos<-get_playlist_items(filter= c(playlist_id=playlistid))

# Video ids
video_ids <- as.vector(playlist_videos$contentDetails.videoId)

# Function to scrape stats for all videos
get_all_stats <- function(id) {
  get_stats(id)
}

# Get stats and convert results to data frame
video_stats <- lapply(video_ids, get_all_stats)
video_stats_df <- do.call(rbind, lapply(video_stats, data.frame))

# Convert list to data frame
View(video_stats_df)

# Convert text in the count columns to number
video_stats_df <- video_stats_df %>% mutate_at(c('statistics_viewCount','statistics_likeCount','statistics_favoriteCount','statistics_commentCount'), as.numeric)

# View results
View(video_stats_df)

# Removes "statistics_" from column names
names(video_stats_df) <- sub("^statistics_", "", names(video_stats_df))

# View results
View(video_stats_df)

# Save video stats to a csv file in working directory
write.csv(video_stats_df, file='YouTubePlaylistVideoStats.csv')

# Create video stat plots displaying various counts (like, comments) against view count
# "[,-1]" removes first column "()"id" from the data frame
# geom_point creates a scatterplot
p1 = ggplot(data = video_stats_df[, -1]) + geom_point(aes(x = viewCount, y = likeCount))
p2 = ggplot(data = video_stats_df[, -1]) + geom_point(aes(x = viewCount, y = commentCount))
grid.arrange(p1, p2, ncol = 1)

###########################################################################################################
# Collect comments on videos in playlist and plot word clouds of comments
###########################################################################################################

# Install tm, SnowballC and wordcloud packages for text preprocessing and word clods
install.packages('tm')
install.packages('SnowballC')
install.packages('wordcloud')

# Load the libraries into current session
library(tm)
library(SnowballC)
library(wordcloud)

# Create function get_video_comments that retrieves the comments based on an id
get_video_comments <- function(id){
  commentCount=get_stats(id)$statistics_commentCount # get comment count for video
  if (commentCount>0) { # collects comments if the comment count is greater than zero
    get_all_comments(c(video_id = id), max_results = 1000)
  }
}

# Call function get_video_comments on all ids in Video_ids to collect their comments
comments=lapply(as.character(video_ids), get_video_comments)

# View info on comments on first video as a data frame
View(data.frame(comments[1]))
write.csv(data.frame(comments[1], file="VideoComments1.csv"))
# View info on comments on second video as a data frame
View(data.frame(comments[2]))
write.csv(data.frame(comments[2], file="VideoComments2.csv"))
# Get comments text from comments data list
comments_text = lapply(comments,function(x){
  as.character(x$textOriginal)
})

# View comments text on first video as a data frame
View(data.frame(comments_text[1]))
write.csv(data.frame(comments_text[1], file="VideoComments1text.csv"))
# Use reduce function to merge all data lists on comments on different videos into one variable
text = Reduce(c, comments_text)  # text is now a data frame that has comments on all videos
View(text)

# Create text corpus using comment text
comments_corp=Corpus(VectorSource(text))

# Text processing and create document-term matrix
comments_DTM=DocumentTermMatrix(comments_corp,control=list(removePunctuation=T,removeNumbers=T,stopwords=T))

# Displays first five terms in DTM
as.matrix(comments_DTM[,1:5])

# Create matrix of terms and frequency
comments_terms=colSums(as.matrix(comments_DTM))
comments_terms_matrix=as.matrix(comments_terms)
comments_terms_matrix

# Create word cloud
wordcloud(words=names(comments_terms), freq=comments_terms, vfont=c('serif', 'bold italic'), colors=brewer.pal(8, 'Dark2'), random.order = FALSE)
