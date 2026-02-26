%% Hot knife payoff
%%Estimate of time it takes to collect stack with 
%%less then a given proportion of errors (errCrit) give an 
%%error rate during cutting (errRate) and a particular 
%%length of run

errRate = [.001 .001]; %frequency of errors for a condition
errCrit = .001;  %proportion of errors allowed
trials = [30000 3000]; %number of sections in trial

maxC = 0; %counter for graph
reps = 1000; % number of reps for each trial
for t = 1: length(trials) % run trial
    numc = zeros(reps,1);  %collect section number
    numSec = trials(t); % set section number
    errLim = errCrit * trials(t); %set max number of errors
    for r = 1:reps; % run repetitions
        c = 0; % count sections
        i = 0;  %prime run
        while i < numSec%lastI < 100
            e = 0; %set error counter
            for i = 1:numSec % start run
                c = c + 1; % count total sections
                if rand<errRate(t) %if error is made
                    e = e + 1; % count error
                    if (e/i) > errCrit ,break,end  %if too many errrors, start over
                end %end if error
            end % end run
        end %end trial
        numc(r) = c/1000;  % collect section number / 1000
    end %end experiment
    
    
    subplot(length(trials),1,t)  %plot
    maxC = max(maxC,max(numc));
    hist(numc,0:max(numc)/100:max(numc)),pause(.01)
    xlim([0 maxC])
end