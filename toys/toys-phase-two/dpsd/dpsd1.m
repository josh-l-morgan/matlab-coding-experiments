



fsize = 30;
reps = 10000;
totSalt = fsize * fsize ;
newSaltThresh = .1;
addFrac = .01; %fraction of salt hits that stay
lossRate = .0001;
showMod = 100;


field = zeros(fsize,fsize,3);
salt = zeros(fsize);
solut = zeros(fsize);

salt(1:3,:) = 1;
saltCol = [1 1 5];
%saltCol = [0 0 1];
saltFilt = [.5 1 .5 ; 1 1 1; .5 1 .5];
saltFilt = saltFilt/sum(saltFilt(:));
totSalt = fsize^2 * .5;

image(flipud(uint8(field)))
%set(gca,'LooseInset',get(gca,'TightInset'))

%set(gca,'XColor','none')


%%

for r = 1:reps
    
    saltProb = salt * 0;
    
    %% add salt
    saltProb = imfilter(salt,saltFilt); % available sites
    saltRand = rand(fsize) .* (1-salt); % available salt
    
    saltRand = saltRand * (totSalt-sum(salt(:)))/sum(saltRand(:)); % normalize to what is left
    
    saltHits = saltProb.^2 .* saltRand ;
    newSalt = saltHits * addFrac;
    salt = salt + newSalt; % add
    
    %% subtract salt
    
    soluteProb = imfilter(1-salt,saltFilt); % available sites
    soluteRand = rand(fsize) .* salt; % available salt
      
    soluteHits = soluteProb^2 .* soluteRand ;
    lostSalt = soluteHits * lossRate;
    salt = salt - lostSalt; % add
    
    % normalize salt
    salt(salt<0) = 0;
    salt(salt>1) = 1;
    
    
    %% show salt
    field = field * 0;
    colSalt = cat(3,saltCol(1) * salt, saltCol(2) * salt, saltCol(3) * salt);
    
    field = field + colSalt * 255;
   % field(:,:,1) = saltProb * 255;
    %field(:,:,2) = newSalt * 255;
    
    if mod(r,showMod) == 0
        image(flipud(uint8(field)))
        disp(sprintf('showing rep %d',r'))
        pause(.01)
    end
    
    
end









