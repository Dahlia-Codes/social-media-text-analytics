#####################################################################################################################
# Collect thread data based on keywords
#####################################################################################################################
# Install package
install.packages('RedditExtractoR')
library(RedditExtractoR)
# setwd("<project folder>")  # set your working directory
# Search Reddit for threads that contain terms "The Odyssey movie" posted within the last month, sorted by hot threads
reddit_threads <- find_thread_urls(keywords = "The Odyssey movie", sort_by="top",  period="month")
View(reddit_threads)
# Collect all posts under the first ten threads (URLs)
analytics_reddit_posts <- get_thread_content(reddit_threads$url[1:10]) # Collect comments on first 10 threads
analytics_reddit_comments=as.data.frame(analytics_reddit_posts$comments) # Convert to data frame
analytics_reddit_comments$Post=rownames(analytics_reddit_comments) # Add row number as post ID
View(analytics_reddit_comments)
# Remove comments by AutoModerator
analytics_reddit_comments=subset(analytics_reddit_comments, analytics_reddit_comments$author!="AutoModerator")
# Remove comments that have been deleted
analytics_reddit_comments=subset(analytics_reddit_comments, analytics_reddit_comments$comment!="[deleted]")
View(analytics_reddit_comments)
write.csv(analytics_reddit_comments, file="Analytics Reddit Comments The Odyssey Movie.csv")

#####################################################################################################################
# Combine thread comments and initiating posts
#####################################################################################################################
# Uses Reddit data collected earlier and keep only post ID and post text
Reddit=data.frame(analytics_reddit_comments$Post, analytics_reddit_comments$comment)
colnames(Reddit)=c('Post', 'Comment') # rename columns
View(Reddit)
write.csv(Reddit, file="Reddit text.csv")
# Add the ten thread initiating posts
for (i in 1:10) {

  Reddit=rbind(Reddit, c(as.numeric(Reddit$Post[nrow(Reddit)])+1, paste(reddit_threads$title[i], ' ', reddit_threads$text[i]))) # Add a post ID and post text

}
View(Reddit)
write.csv(Reddit, file="Reddit text and postID.csv")
# Load the libraries into current session
library(tm)
library(SnowballC)
library(wordcloud)
# Defining text
text <- Reddit$Comment
text <- as.character(text)
# Remove missing/blank entries
text <- text[!is.na(text)]
text <- text[text != ""]
text <- text[text != "[deleted]"]
# Create text corpus using comment text
comments_corp=Corpus(VectorSource(text))
# Text processing and create document-term matrix
comments_DTM=DocumentTermMatrix(comments_corp,control=list(removePunctuation=T,removeNumbers=T,stopwords=T))
# Create matrix of terms and frequency
comments_terms=colSums(as.matrix(comments_DTM))
comments_terms_matrix=as.matrix(comments_terms)
comments_terms_matrix
# Create word cloud
wordcloud(words=names(comments_terms), freq=comments_terms, vfont=c('serif', 'bold italic'), colors=brewer.pal(8, 'Dark2'), random.order = FALSE)

#####################################################################################################################
# Named entity extraction
#####################################################################################################################
system("java -version")
Sys.getenv("JAVA_HOME")
install.packages('rJava')
install.packages('NLP')
install.packages('openNLP')
# Get timeout option
getOption('timeout')
# Set timeout option
options(timeout=300)
install.packages('openNLPmodels.en', repos='http://datacube.wu.ac.at/', type='source')
install.packages("stringi")
library(stringi)
library(NLP)
library(openNLP)
library(openNLPmodels.en)

# Set up annotators for person, organization, location, date, money and percentage
person_annotator=Maxent_Entity_Annotator(kind='person')
organization_annotator=Maxent_Entity_Annotator(kind='organization')
location_annotator=Maxent_Entity_Annotator(kind='location')
date_annotator=Maxent_Entity_Annotator(kind='date')
money_annotator=Maxent_Entity_Annotator(kind='money')
percentage_annotator=Maxent_Entity_Annotator(kind='percentage')
# Create empty data frame to hold extracted entities
RedditEntities=data.frame(Post=numeric(), Type=character(), Entity=character(), Position=numeric(), stringsAsFactors=FALSE)
#repeat for each row in dataframe
#ensure post is string
#tokenize post
#annotate  tokens
#extract portion of post tagged as  entity and
#append to RedditEntities dataframe
for (post in 1:nrow(Reddit))  # repeat for each row in dataframe
{
  RedditText=as.String(Reddit[post,2]) # retrieve text
  RedditText=stri_trim_both(RedditText) # Remove leading and trailing white spaces
  if (RedditText=="") {}  # If RedditText is not empty then perform the functions in else
  else  {
    RedditTokens=annotate(RedditText, list(Maxent_Sent_Token_Annotator(), Maxent_Word_Token_Annotator())) # set up annotator
    RedditPersTokens=annotate(RedditText, list(person_annotator), RedditTokens) # set up annotator for persons
    RedditOrgsTokens=annotate(RedditText, list(organization_annotator), RedditTokens) # set up annotator for organizations
    RedditLocsTokens=annotate(RedditText, list(location_annotator), RedditTokens) # set up annotator for locations
    RedditDatsTokens=annotate(RedditText, list(date_annotator), RedditTokens) # set up annotator for dates
    RedditMonsTokens=annotate(RedditText, list(money_annotator), RedditTokens) # set up annotator for monies
    RedditPctsTokens=annotate(RedditText, list(percentage_annotator), RedditTokens) # set up annotator for percentages

    RedditPerson=subset(RedditPersTokens,RedditPersTokens$features=='list(kind = "person")') # extract persons
    RedditOrganization=subset(RedditOrgsTokens,RedditOrgsTokens$features=='list(kind = "organization")') # extract organizations
    RedditLocation=subset(RedditLocsTokens,RedditLocsTokens$features=='list(kind = "location")') # extract locations
    RedditDate=subset(RedditDatsTokens,RedditDatsTokens$features=='list(kind = "date")') # extract dates
    RedditMoney=subset(RedditMonsTokens,RedditMonsTokens$features=='list(kind = "money")') # extract monies
    RedditPercentage=subset(RedditPctsTokens,RedditPctsTokens$features=='list(kind = "percentage")') # extract percentages

    # Add extracted persons to dataframe containing extracted entities
    for (i in 1:nrow(as.data.frame(RedditPerson))) # repeat for each row in the persons list
    {
      if (nrow(as.data.frame(RedditPerson))>0) {
        RedditEntities=rbind(RedditEntities, cbind(post, 'Person', substr(paste(RedditText, collapse=' '),
                                                                          RedditPerson$start[i],RedditPerson$end[i]),RedditPerson$start[i])) # add post ID, 'Person', name of person extracted, and start position in text into dataframe
      }
    }

    # Add extracted organizations to dataframe containing extracted entities
    for (i in 1:nrow(as.data.frame(RedditOrganization)))
    {
      if (nrow(as.data.frame(RedditOrganization))>0) {
        RedditEntities=rbind(RedditEntities, cbind(post, 'Organization', substr(paste(RedditText, collapse=' '),
                                                                                RedditOrganization$start[i],RedditOrganization$end[i]),RedditOrganization$start[i]))
      }
    }

    # Add extracted locations to dataframe containing extracted entities
    for (i in 1:nrow(as.data.frame(RedditLocation)))
    {
      if (nrow(as.data.frame(RedditLocation))>0) {
        RedditEntities=rbind(RedditEntities, cbind(post, 'Location', substr(paste(RedditText, collapse=' '),
                                                                            RedditLocation$start[i],RedditLocation$end[i]),RedditLocation$start[i]))
      }
    }

    # Add extracted dates to dataframe containing extracted entities
    for (i in 1:nrow(as.data.frame(RedditDate)))
    {
      if (nrow(as.data.frame(RedditDate))>0) {
        RedditEntities=rbind(RedditEntities, cbind(post, 'Date', substr(paste(RedditText, collapse=' '),
                                                                        RedditDate$start[i],RedditDate$end[i]),RedditDate$start[i]))
      }
    }

    # Add extracted monies to dataframe containing extracted entities
    for (i in 1:nrow(as.data.frame(RedditMoney)))
    {
      if (nrow(as.data.frame(RedditMoney))>0) {
        RedditEntities=rbind(RedditEntities, cbind(post, 'Money', substr(paste(RedditText, collapse=' '),
                                                                         RedditMoney$start[i],RedditMoney$end[i]),RedditMoney$start[i]))
      }
    }

    # Add extracted percentages to dataframe containing extracted entities
    for (i in 1:nrow(as.data.frame(RedditPercentage)))
    {
      if (nrow(as.data.frame(RedditPercentage))>0) {
        RedditEntities=rbind(RedditEntities, cbind(post, 'Percentage', substr(paste(RedditText, collapse=' '),
                                                                              RedditPercentage$start[i],RedditPercentage$end[i]),RedditPercentage$start[i]))
      }
    }
  }
}
#rename columns
colnames(RedditEntities)=c('Post', 'Type', 'Entity', 'Position')
View(RedditEntities)
RedditEntities[] <- lapply(RedditEntities, function(x) {
  if (is.character(x)) iconv(x, from = "", to = "UTF-8", sub = "")
  else x
})
write.csv(RedditEntities, file = "RedditEntities.csv", row.names = FALSE, fileEncoding = "UTF-8")

#merge entity tags with posts
RedditExtratedEntities=merge(RedditEntities, Reddit, by.x='Post', by.y='Post')
View(RedditExtratedEntities)
write.csv(RedditExtratedEntities, file = "RedditExtratedEntities.csv", row.names = FALSE, fileEncoding = "UTF-8")
