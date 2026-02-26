clear all
%
reps = 1;
trials = 1;

clear exp

%field
fSize = 1024;
field = zeros(fSize);
rfField = field;
stimField = field;

%% shift orientation field
exp(1).rfXs = fSize/2 + [0:5:100];
rfNum = length(exp(1).rfXs);
exp(1).rfAs = zeros(1,rfNum);
exp(1).rfYs = fSize/2 + exp(1).rfXs * 0;
exp(1).rfL = ones(1,rfNum)*300;
exp(1).title = 'oriented RF';

%% Shift round field
exp(2).rfXs = fSize/2 + [0:5:100];
rfNum = length(exp(2).rfXs);
exp(2).rfAs = zeros(1,rfNum);
exp(2).rfYs = fSize/2 + exp(2).rfXs * 0;
exp(2).rfL = ones(1,rfNum)*1;
exp(1).title = 'round RF';

% %% Tilt orientation field
% exp(3).rfAs = pi/32 * [0:7];
% rfNum = length(exp(3).rfAs);
% exp(3).rfXs = fSize/2 + zeros(1,rfNum);
% exp(3).rfYs = fSize/2 + [0:5:100] * 0;
% exp(3).rfL = ones(1,rfNum)*1000;

experiments = length(exp);

%receptive field parameters
rfL = 1000;
rfSigma = 50;
rfY = fSize/2;
hL = 1; %drawing precision size

%Bar parameters
bL = 800;
bW = 50;
bAs = pi/16 * [0:15] + pi * 1/4;
bX = fSize/2;
bY = fSize/2;

%Make round RF gaussian
rfRound = fspecial('gaussian',rfSigma * 10, rfSigma);
rfRound = rfRound/max(rfRound(:));

%%Make disk for stimulus
bRound = fspecial('disk',bW);
bRound = rfRound/max(rfRound(:));
bSE = strel('disk',bW/2);

clear responseMag
for e = 1:length(exp)
    e
    rfAs = exp(e).rfAs;
    rfXs = exp(e).rfXs;
    rfYs = exp(e).rfYs;
    rfL = exp(e).rfL;
    
    %% Make RFs
    trials = length(rfAs);
    
    for t = 1:trials
        rfA = rfAs(t);
        rfXd = rfXs(t) + sin(rfA)*(-rfL/2 : hL : rfL/2);
        rfYd = rfYs(t) + cos(rfA) * (-rfL/2 : hL : rfL/2);
        
        fieldInds = sub2ind(size(field),round(rfYd),round(rfXd));
        rfField = rfField * 0;
        rfField(fieldInds) = 1;
        rfField = convn(rfField,rfRound,'same');
        rfField = rfField/max(rfField(:));
        
            angles = length(bAs);
            for a = 1:angles
                bA = bAs(a);
                
                %% Make Stim
                bXd = bX + sin(bA)*(-bL/2 : hL : bL/2);
                bYd = bY + cos(bA) * (-bL/2 : hL : bL/2);
                
                barInds = sub2ind(size(field),round(bYd),round(bXd));
                stimField = stimField * 0;
                stimField(barInds) = 1;
                stimField = imdilate(stimField,bSE,'same');
                stimField = stimField/max(stimField(:));
                
                %% Response
                responseField = stimField .* rfField;
                responseMag{e}(t,a) = sum(responseField(:));
                
                %% Show
                showCol(:,:,3) = rfField;
                showCol(:,:,2) = stimField;
                showCol(:,:,1) = responseField;
                
                subplot(1,2,1)
                if 1;%a == 1
                image(uint8(showCol*256))
                pause(.001)
                end
                
            end % end angles
        
    end %end trials
    
    subplot(1,experiments * 2, experiments + e) 
    title(exp(e).title)
    showResponse = responseMag{e};
    showResponse = showResponse/max(showResponse(:));
    colormap jet(100)
    image(showResponse*100)
    pause(.01)
    xticks([1:2:length(bAs)])
    xticklabels(round(bAs([1:2:length(bAs)])))
    yticks([1:2:length(rfXs)])
    yticklabels(rfXs([1:2:length(rfXs)])-(fSize/2))
    
    
end %end experiment








