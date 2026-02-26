     colormap gray(256)
fsize = 100;
field = zeros(fsize);
image(field);

butNam = {'open','normal','extend','alt'};


axon.color = [.5 .5 .5]
axon.terminals = 0;
axon.branch = {[1 1]};
axon.trace = {[1 1]};
c = 0
pts = drawLine;
while 1
pause(.01)

           % 
            if isstruct(pts) %was there a keypress?
                key = lower(pts.Key)
                if strcmp(key,'q'),    
                    'break'
                end
            else
                button = get(gcf, 'SelectionType')
                butNum = find(strcmp(button,butNam));
            end
            image(field),pause(1)
            butNum
            if butNum == 2
                axon.trace{length(axon.trace)+1} = pts;
                axon.branch{length(axon.trace)+1} = [];
            end
            
            %% Grow
            gather = [];
            c = c +1
            for t = 1:length(axon.trace)
                bLength = size(axon.branch{t},1)
               if bLength < size(axon.trace{t})
                    axon.branch{t}(bLength+1,:) = axon.trace{t}(bLength+1,:);
               elseif bLength > size(axon.trace{t})
                  axon.branch{t} = axon.branch{t}(1:end-1,:);
               end
               gather = [gather ; axon.branch{t}]
            end
            
            
            %% Display
            gather = round(gather);
            gatherID = sub2ind(size(field),gather(:,1),gather(:,2));
            field(gatherID) = 1000;
            image(field),pause(.01)
            
            
end