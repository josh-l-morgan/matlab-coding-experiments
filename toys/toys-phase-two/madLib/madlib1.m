


n = {'hat' 'dog' 'jibjab' 'mom' 'book' 'tv' 'sox' 'dumpling'};
pn = {'chicks' 'bricks' 'dumplings' 'marshmellows' 'goats' 'toys' 'yen'};
p = {'Odyss' 'Mom' 'Charlie' 'Dad' 'Fox'};
v = {'jump' 'wiggle' 'watch' 'spank' 'cry'};
aj = {'furry' 'green' 'burnt' 'spiky'};
ad = ['hurridly'];

sen = {'I want to ' v ' the ' n '. Why is the ' n ' ' v 'ing ' p '? '...
    'The ' aj ' ' n ' is ' ad ' ' v 'ing with ' pn '.' };

sen = {'You can buy five ' pn ' for nine ' pn '.'};
madlib = sen{1};
for i = 2:length(sen)
    w = sen{i};
    if ischar(w)
        madlib = [madlib w];
    else
        madlib = [madlib w{fix(rand * length(w))+1}];
    end

end

madlib
