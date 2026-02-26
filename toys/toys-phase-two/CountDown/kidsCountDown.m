
deadline = [7 20 0];
numSec = [360 60 1];

%%
secLeft = 1;
while secLeft >0;
    pause(1)
    now = clock;
    allSec = (deadline - now(4:6)).*numSec;
    secLeft = sum(allSec);
    if secLeft>0
        sprintf('%.0f seconds before %d:%d',secLeft, deadline(1), deadline(2))
    else
        sprintf('Time is up! Go to school!')

    end
end
%%