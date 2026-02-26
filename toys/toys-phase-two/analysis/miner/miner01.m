



reps = 10000;









m1Num = 0;
m2Num = 1;
m3Num = 0;
numDup = 1;

m1s = 3;
m2s = 3;
m3s = 3;


baseDamage = 1;
m1Mult = [2 2 2.5];
m1Freq = [.33 .4 .4];
m2Freq = .04;
m2Mult = [10 20 30];
m3Mult = {[0 1 1 1 1 1 1 1 1 1 2 3 4];[0 0 1 1 1 1 2 2 3 3 4]; [0 0 1 1 1 1 2 2 3 3 4]};


rV = zeros(reps,numDup);
for r = 1:reps

    for d = 1:numDup
    v = baseDamage;

    %%M1
    for i = 1: m1Num
        if rand <= m1Freq(m1s)
            v = v * m1Mult(m1s);
        end
    end


    %%M2
    for i = 1: m2Num
        if rand <= m2Freq
            v = v * m2Mult(m2s);
        end
    end

    %%M3
    for i = 1: m3Num
        mult = m3Mult{m3s}(ceil(rand*length(m3Mult{m3s})));
        if (m3s==3) & (mult == 0)
            mult = m3Mult{m3s}(ceil(rand*length(m3Mult{m3s})));
            mult = mult * .85;
        end
        v = v* mult;

    end


    rV(r,d) = v;

    end

end

hist(rV(:),1:max(rV(:)))
meanV = mean(rV(:))
variance = var(rV(:))




