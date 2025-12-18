class AudioRank
	RankF = 0;
	RankD = 5;
	RankDPlus = 6;
	RankC = 1;
	RankCPlus = 7;
	RankB = 2;
	RankBPlus = 8;
	RankA = 3;
	RankAPlus = 4;
	RankS = 9;
end

RANKS_LOW_TO_HIGH = [
	AudioRank::RankF,
	AudioRank::RankD,
	AudioRank::RankDPlus,
	AudioRank::RankC,
	AudioRank::RankCPlus,
	AudioRank::RankB,
	AudioRank::RankBPlus,
	AudioRank::RankA,
	AudioRank::RankAPlus,
	AudioRank::RankS,
]

RANK_TO_INDEX = {}
INDEX_TO_RANK = {}

(1..RANKS_LOW_TO_HIGH.length).each { |index|
	rank = RANKS_LOW_TO_HIGH[index]
	RANK_TO_INDEX[rank] = index
	INDEX_TO_RANK[index] = rank
}

def audio_rank_to_index(audio_rank)
	if RANK_TO_INDEX.include?(audio_rank)
		return RANK_TO_INDEX[audio_rank]
	else
		return 0
	end
end

def index_to_audio_rank(index)
	if INDEX_TO_RANK.include?(index)
		return INDEX_TO_RANK[index]
	else
		return AudioRank::RankF
	end
end