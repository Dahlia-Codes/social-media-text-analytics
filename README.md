# Social Media Text Analytics

R and Python scripts that collect and analyze public social media text from Reddit, YouTube, and X (Twitter). Techniques covered: topic modeling (LDA), sentiment and emotion scoring, named entity extraction, word clouds, and reply and retweet network analysis.

**Author:** L. Allego | Built during graduate analytics coursework (MS in Business Analytics and AI, healthcare analytics specialization)

## What is in this repository

| File | Language | What it does |
|---|---|---|
| `reddit-text-and-entity-analysis.R` | R | Collects Reddit threads and comments on a keyword, builds a document-term matrix and word cloud, then extracts people, organizations, locations, dates, money, and percentages with openNLP and merges the entities back to the posts |
| `reddit-topic-model-lda.R` | R | Collects Reddit threads on a keyword and fits LDA topic models (Gibbs sampling) with topicmodels, comparing k = 3, 8, and 18 topics, then attaches topic assignments and topic density to each post |
| `reddit-reply-network-analysis.R` | R | Builds a who-replied-to-whom network from Reddit comment IDs, removes deleted users and AutoModerator, and plots communities and centrality with igraph |
| `youtube-comment-emotion-analysis.R` | R | Pulls YouTube comments and channel or playlist statistics with tuber, builds word clouds, and scores comments for eight emotions and polarity with the NRC lexicon (syuzhet) |
| `twitter-sentiment-analysis.ipynb` | Python | Cleans tweets and scores them with NLTK's VADER sentiment analyzer |
| `twitter-lda-topic-model.ipynb` | Python | Collects tweets on a keyword, preprocesses text, fits an LDA model with gensim, and visualizes topics with pyLDAvis |
| `retweet-network-analysis.ipynb` | Python | Builds a retweet network with NetworkX and computes degree, closeness, betweenness, and eigenvector centrality |
| `twitter-wordcloud.ipynb` | Python | Builds shaped word clouds from tweets on a keyword |
| `masks/` | Images | Shape images used by the word cloud notebook (see the README inside) |

## Where this code comes from

These scripts began as guided exercises that follow published tutorials and package documentation (for example the tuber, RedditExtractoR, NLTK, and gensim guides). I adapted them to my own search topics and extended them. The pieces I built or reworked myself include the reply-network construction loop in `reddit-reply-network-analysis.R`, merging extracted entities back to the original posts, and the multi-step cleaning and comparison of topic outputs. The code is shared as a record of applied practice, not as original research methods.

## Running the code

**Credentials.** Placeholders such as `YOUR_CREDENTIAL_HERE` mark where you add your own API keys. Never commit real keys. Set your own working directory where a `setwd` line is commented out.

**Data is not included.** The scripts collect fresh data when run. I did not publish collected posts or comments, out of respect for platform terms and for the people who wrote them. Results will differ from run to run because the searches pull recent content.

**Inputs.** The word cloud notebook loads its shape images from the `masks/` folder. Some notebooks also read spreadsheets that earlier cells write, so run the cells in order.

**R packages:** RedditExtractoR, tm, SnowballC, wordcloud, topicmodels, stringi, NLP, openNLP, igraph, tuber, syuzhet, dplyr, ggplot2, gridExtra.

**Python packages:** tweepy, pandas, numpy, nltk, gensim, spacy, pyLDAvis, networkx, matplotlib, wordcloud, pillow.

## Limitations

- Lexicon-based sentiment scores are rough and miss sarcasm, slang, and context.
- LDA topics depend on preprocessing choices and the number of topics chosen. I did not run formal coherence tuning for every model.
- Samples are small and keyword-driven (about 100 tweets per search; recent Reddit threads), so results are illustrative, not representative.
- Social platform APIs change, so some collection code may need updates.

## License

Code shared for portfolio purposes. Please do not reuse it to submit as your own coursework.
