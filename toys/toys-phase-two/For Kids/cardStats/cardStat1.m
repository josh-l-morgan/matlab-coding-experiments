
%% Build deck

suits = [1 2 3 4];
types = [2:14]';
reps = 1000000;


deck = [];
for i = 1:length(suits)
    deck = cat(1,deck,[types ones(length(types),1)*suits(i)]);
end

deckSize = size(deck,1);

hits = zeros(reps,8);

for r = 1:reps
    
    %%
    shuf = randperm(deckSize);
    deck = deck(shuf,:);
    
    hand = deck(1:5,:);
    
    %%check hand
    flush = 0; house = 0; four = 0;
    twoPair = 0; pair = 0; three = 0;
    strait = 0; straitFlush = 0;
    
    if sum(hand(:,2) == hand(1,2)) == 5
        flush = 1;
    end
    
    histHand = hist(hand(:,1),types);
    
    if sum(histHand == 4)
        four = 1;
    elseif sum(histHand == 3)
        if sum(histHand == 2)
            house = 1;
        else
            three = 1;
        end
    elseif sum(histHand == 2) == 2;
        twoPair = 1;
    elseif sum(histHand == 2) == 1;
        pair = 1;
    end
    
    sortHand = sort(hand(:,1));
    difHand = sortHand(2:end)-sortHand(1:end-1);
    if sum(difHand == 1) == 4
        strait = 1;
    end
    
    if strait & flush
        straitFlush = 1;
        strait = 0;
        flush = 0;
    end
    
    hits(r,:) = [pair twoPair three strait flush house four straitFlush];
    
    
end

hitCell = {'pair', 'twoPair', 'three', 'strait',...
    'flush', 'house', 'four', 'straitFlush'}'
hitCell = [hitCell num2cell(sumHits)']








