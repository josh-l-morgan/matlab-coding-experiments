


mean1s = [10:10:100];
mean2s = [10:10:100];
ns = [10:10:100];
sds = [3:10];

hRange = [0:10:110];
yRange = [0 50];

for n = 1:length(ns);
    for s = 1:length(sds);
        for m1 = 1:length(mean1s)
            for m2 = 1:length(mean2s)
                samp1 = randn(ns(n),1) * sds(s) + mean1s(m1);     
                samp2 = randn(ns(n),1) * sds(s) + mean2s(m2); 
                [t p] = ttest(samp1,samp2);
                P(n,s,m1,m2) = p;
                se(n,s,m1,m2) = std(samp1)/sqrt(ns(n)-1);
                
                
                if ( p < .05) & ( p > .04)
                    [ns(n), sds(s), mean1s(m1), mean2s(m2),p]
                    se1 = std(samp1)/sqrt(ns(n)-1);
                    se2 = std(samp2)/sqrt(ns(n)-1);
                    h1 = hist(samp1,hRange)
                    h2 = hist(samp2,hRange)
                    bar(hRange,[h1; h2]')
                    figText = sprintf('target means  = %d,    %d\n n = %d, sd = %d \n sample means(se) = %0.0f(+-%2.02f),    %0.0f(+-%2.02f) \n p = %0.05f ',...
                        mean1s(m1), mean1s(m2),ns(n), sds(s),mean(samp1),se1, mean(samp2),se2, p);
                    text(-5, 0.9 * max(yRange), figText)
                    ylim(yRange)
                    pause
                end
                
            end
        end
    end
end