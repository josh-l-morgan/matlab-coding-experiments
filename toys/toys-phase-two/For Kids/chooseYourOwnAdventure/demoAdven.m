function[story] = demoStory();

page(1).text = 'This is test page 1';
page(1).imagePath = [];
page(1).choiceText = {'jump to 2', 'jump to 3','jump to 4'};
page(1).choiceTarget = [ 2 3 4];



page(2).text = 'This is test page 2';
page(2).imagePath = [];
page(2).choiceText = {'jump to 1', 'jump to 3','jump to 4'};
page(2).choiceTarget = [ 1 3 4];



page(3).text = 'This is test page 3';
page(3).imagePath = [];
page(3).choiceText = {'jump to 2', 'jump to 3','jump to 4'};
page(3).choiceTarget = [ 2 3 4];



page(4).text = 'The End';
page(4).imagePath = [];
page(4).choiceText = {'Play Again?'};
page(4).choiceTarget = [ 1];


story.page = page;
story.title = 'test Title';