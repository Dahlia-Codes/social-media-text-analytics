#####################################################################################################################
# Collect thread data based on keywords
#####################################################################################################################

# Install package
install.packages('RedditExtractoR')
library(RedditExtractoR)

# Search Reddit for threads that contain terms "supreme court" posted within the last month, sorted by hot threads
reddit_threads <- find_thread_urls(keywords = "supreme court", sort_by="top",  period="month")
View(reddit_threads)

# Collect thread URLs and texts
supremecourt_reddit_threads <- data.frame(cbind(reddit_threads$url, paste(reddit_threads$title, ' ', reddit_threads$text)))

colnames(supremecourt_reddit_threads)=c('URL','Text')
View(supremecourt_reddit_threads)
# setwd("<project folder>")  # set your working directory
write.csv(supremecourt_reddit_threads, file='supreme court reddit threads.csv')

######################################################################################################################
# TOPIC MODELING VIA LATENT DIRICHLET ALLOCATION
######################################################################################################################

install.packages('tm')
library(tm)

install.packages('topicmodels')
library(topicmodels)

RedditCorp=Corpus(VectorSource(supremecourt_reddit_threads$Text))

# Text preprocessing
RedditCorp=tm_map(RedditCorp,content_transformer(tolower))

#other pre-processing tasks
RedditCorp=tm_map(RedditCorp, removeWords, stopwords('english')) # Remove stop words
RedditCorp=tm_map(RedditCorp, removePunctuation) # Remove punctuation marks
RedditCorp=tm_map(RedditCorp, removeNumbers) # Remove numbers
RedditCorp=tm_map(RedditCorp, stripWhitespace) # Remove whitespace

# Calculate the DTM
RedditDTM=as.matrix(DocumentTermMatrix(RedditCorp))

# Find indices of rows with all zeros
row_with_all_zeros = as.integer(which(rowSums(RedditDTM) == 0))

# Remove rows with all zeros from Reddit threads
if (length(row_with_all_zeros)>0) {
supremecourt_reddit_threads=supremecourt_reddit_threads[-row_with_all_zeros,]

# Remove rows with all zeros in the DTM
RedditDTM <- RedditDTM [which(rowSums(RedditDTM) > 0), ]
}

View(RedditDTM)
write.csv(RedditDTM, file="RedditDTM.csv")

# Compare topic counts (k = 3, 8, 18); k is the number of topics we think we have
# Gibbs sampling is an alternative to VEM
for (k in c(3, 8, 18)) {
  RedditTopics = LDA(RedditDTM, method='Gibbs', k=k, control=list(seed = 77))
  print(terms(RedditTopics, 10))

  # Term-topic densities (natural log of probabilities, hence negative)
  RedditTerms = data.frame(row.names(t(as.matrix(RedditDTM))), t(as.matrix(RedditTopics@beta)))
  colnames(RedditTerms) = c('Term', paste0('Topic', 1:k))

  # Re-order to highlight the top terms for the 1st topic
  RedditTerms = RedditTerms[order(RedditTerms$Topic1, decreasing = TRUE),]
  print(RedditTerms[1:20,])

  # Add the dominant topic and each topic's density (gamma) to the posts data frame
  RedditPosts = data.frame(supremecourt_reddit_threads, Topic=topics(RedditTopics))
  RedditPosts = data.frame(RedditPosts, RedditTopics@gamma)
  View(RedditPosts)
  write.csv(RedditPosts, file=paste0('RedditPostsK', k, '.csv'))
}
