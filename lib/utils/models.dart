import 'dart:convert';

import 'package:beauticator/utils/apputil.dart';
import 'package:flutter/material.dart';
import 'package:photofilters/filters/filters.dart';
import 'package:photofilters/filters/preset_filters.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

enum UserAuthStates {
  NOT_LOGGED_IN, // User just opened the app, not logged in
  LOGGING_IN, // The login in process is going on
  LOGGED_IN, // User is logged in
}

enum HomepageState {
  INITIAL,
  USER_SELECTING_IMAGE,
  USER_SELECT_IMAGE_ERROR,
  USER_SELECT_IMAGE_SUCCESS,
  PREDICTION_IN_PROGRESS,
  PREDICTION_ERROR,
  PREDICTION_SUCCESS,
  PERMISSION_DENIED,
}

class PhotoFilters {
  static List<Filter> filters = [
    NoFilter(),
    AdenFilter(),
    AmaroFilter(),
    AshbyFilter(),
    BrannanFilter(),
    BrooklynFilter(),
    CharmesFilter(),
    ClarendonFilter(),
    CremaFilter(),
    DogpatchFilter(),
    EarlybirdFilter(),
    F1977Filter(),
    GinghamFilter(),
    GinzaFilter(),
    HefeFilter(),
    HelenaFilter(),
    HudsonFilter(),
    InkwellFilter(),
    JunoFilter(),
    KelvinFilter(),
    LarkFilter(),
    LoFiFilter(),
    LudwigFilter(),
    MavenFilter(),
    MayfairFilter(),
    MoonFilter(),
    NashvilleFilter(),
    PerpetuaFilter(),
    ReyesFilter(),
    RiseFilter(),
    SierraFilter(),
    SkylineFilter(),
    SlumberFilter(),
    StinsonFilter(),
    SutroFilter(),
    ToasterFilter(),
    ValenciaFilter(),
    VesperFilter(),
    WaldenFilter(),
    WillowFilter(),
    XProIIFilter(),
  ];

  static Map<int, MemoryImage> imagesFiltered = Map<int, MemoryImage>();
}

class Prediction {
  static List<String> quotesFemale = [
    "“I believe in being strong when everything seems to be going wrong. I believe that happy girls are the prettiest girls. I believe that tomorrow is another day, and I believe in miracles.”|Audrey Hepburn",
    "“You educate a man; you educate a man. You educate a woman; you educate a generation.”|Brigham Young",
    "“Whenever you see a successful woman, look out for three men who are going out of their way to try to block her.”|Yulia Tymoshenko",
    "“It takes a great deal of courage to stand up to your enemies, but even more to stand up to your friends.”|J. K. Rowling",
    "“I am a woman with thoughts and questions and sh*t to say. I say if I’m beautiful. I say if I’m strong. You will not determine my story. I will.”|Amy Schumer",
    "“It’s possible to climb to the top without stomping on other people.”|Taylor Swift",
    "“Doubt is a killer. You just have to know who you are and what you stand for.”|Jennifer Lopez",
    "“Life shrinks or expands in proportion to one’s courage.”|Anais Nin",
    "“She was powerful not because she wasn’t scared but because she went on so strongly, despite the fear.”|Atticus",
    "“And one day she discovered that she was fierce and strong, and full of fire and that not even she could hold herself back because her passion burned brighter than her fears.”|Mark Anthony",
    "“I love to see a young girl go out and grab the world by the lapels. Life’s a b*tch. You’ve got to go out and kick ass.”|Maya Angelou",
    "“Take criticism seriously, but not personally. If there is truth or merit in the criticism, try to learn from it. Otherwise, let it roll right off you.”|Hillary Clinton",
    "“We realize the importance of our voices only when we are silenced.”|Malala Yousafzai",
    "“If you don’t like being a doormat then get off the floor.”|Al Anon",
    "“The best protection any woman can have … is courage.”|Elizabeth Cady Stanton",
    "“Don’t compromise yourself. You are all you’ve got. There is no yesterday, no tomorrow, it’s all the same day.”|Janis Joplin",
    "“The most common way people give up their power is by thinking they don’t have any.”|Alice Walker",
    "“One of the most courageous things you can do is identify yourself, know who you are, what you believe in and where you want to go.”|Sheila Murray Bethel",
    "“Everyone has inside of her a piece of good news. The good news is that you don’t know how great you can be, how much you can love, what you can accomplish, and what your potential is.”|Anne Frank",
    "“Doubt is a killer. You just have to know who you are and what you stand for.”|Jennifer Lopez",
    "“No one can make you feel inferior without your consent.”|Eleanor Roosevelt",
    "“You are more powerful than you know; you are beautiful just as you are.”|Melissa Etheridge",
    "“Do you want to meet the love of your life? Look in the mirror.”|Byron Katie",
    "“The way in which we think of ourselves has everything to do with how our world sees us and how we see ourselves successfully acknowledged by the world.”|Arlene Rankin",
    "“If you look at what you have in life, you’ll always have more. If you look at what you don’t have in life, you’ll never have enough.”|Oprah Winfrey",
    "“You have to have confidence in your ability, and then be tough enough to follow through.”|Rosalynn Carter",
    "“If you’re not making mistakes, then you’re not making decisions.”|Catherine Cook",
    "“If it’s a good idea, go ahead and do it. It’s much easier to apologize than it is to get permission.”|Grace Hopper",
    "“It’s not your job to like me, it’s mine.”|Byron Katie",
    "“Buckle up, and know that it’s going to be a tremendous amount of work, but embrace it.”|Tory Burch",
    "“I attribute my success to this: I never gave or took an excuse.”|Florence Nightingale",
    "“What makes you different or weird, that’s your strength.”|Meryl Streep",
    "“Define success on your own terms, achieve it by your own rules, and build a life you’re proud to live.”|Anne Sweeney",
    "“Successful women are not liked. I think the biggest danger for women in science is colleagues who are not as good as you are.”|Christiane Nusslein-Volhard",
    "“Whenever you see a successful woman, look out for three men who are going out of their way to try to block her.”|Yulia Tymoshenko",
    "“I never dreamed about success. I worked for it.”|Estée Lauder",
    "“Once you figure out what respect tastes like, it tastes better than attention.”|Pink",
    "“Any woman who understands the problems of running a home will be nearer to understanding the problems of running a country.”|Margaret Thatcher",
    "“A man’s got to do what a man’s got to do. A woman must do what he can’t.”|Rhonda Hansome",
    "“Great minds discuss ideas; average minds discuss events; small minds discuss people.”|Eleanor Roosevelt",
    "“I do not wish [women] to have power over men; but over themselves.”|Mary Wollstonecraft",
    "“A woman with a voice is, by definition, a strong woman.”|Melinda Gates",
    "“I’m not afraid of storms, for I’m learning to sail my ship.”|Louisa May Alcott",
    "“Don’t let anyone rob you of your imagination, your creativity, or your curiosity. It’s your place in the world; it’s your life.”|Dr. Mae Jemison",
    "“Words have power. TV has power. My pen has power.”|Shonda Rhimes",
    "“Power is not given to you. You have to take it.”—Beyoncé Knowles",
    "“A lady’s imagination is very rapid; it jumps from admiration to love, from love to matrimony in a moment.”|Jane Austen (Read more Jane Austen quotes.)",
    "“I am no bird; and no net ensnares me: I am a free human being with an independent will.”|Charlotte Brontë",
    "“You educate a man; you educate a man. You educate a woman; you educate a generation.”|Brigham Young",
    "“Above all, be the heroine of your life, not the victim.”|Nora Ephron",
    "“What would men be without women? Scarce, sir…mighty scarce.”|Mark Twain",
    "“As a woman I have no country. As a woman I want no country. As a woman, my country is the whole world.”|Virginia Woolf",
    "“The thing women have yet to learn is nobody gives you power. You just take it. ”|Roseanne Barr",
    "“No woman wants to be in submission to a man who isn’t in submission to God!”|T D Jakes",
    "“A witty woman is a treasure; a witty beauty is a power.”|George Meredith",
    "“When a woman becomes her own best friend life is easier.”|Diane Von Furstenberg",
    "“If you want something said, ask a man; if you want something done, ask a woman.”|Margaret Thatcher",
    "“It took me quite a long time to develop a voice, and now that I have it, I am not going to be silent.”|Madeleine Albright",
    "“Women must learn to play the game as men do.”|Eleanor Roosevelt",
    "“A feminist is anyone who recognizes the equality and full humanity of women and men.”|Gloria Steinem",
    "“I always wanted to be a femme fatale. Even when I was a young girl, I never really wanted to be a girl. I wanted to be a woman.”|Diane von Furstenberg",
    "“Women have discovered that they cannot rely on men’s chivalry to give them justice.”|Helen Keller",
    "“I’m tough, ambitious, and I know exactly what I want. If that makes me a bitch, okay.”|Madonna",
    "“We need to reshape our own perception of how we view ourselves. We have to step up as women and take the lead.”|Beyoncé",
    "“Feminism isn’t about making women stronger. Women are already strong, it’s about changing the way the world perceives that strength.”|G.D. Anderson",
    "“No woman should be told she can’t make decisions about her own body. When women’s rights are under attack, we fight back.”|Kamala Harris",
    "“There is no limit to what we, as women, can accomplish.”|Michelle Obama",
    "“I feel now that the time is come when even a woman or a child who can speak a word for freedom and humanity is bound to speak.”|Harriet Beecher Stowe",
    "“I am not free while any woman is unfree, even when her shackles are very different from my own.”|Audre Lorde",
    "“Freeing yourself was one thing, claiming ownership of that freed self was another.”|Toni Morrison",
    "“You may not control all the events that happen to you, but you can decide not to be reduced by them.”|Maya Angelou ",
    "“The question isn’t who’s going to let me; it’s who is going to stop me.”|Ayn Rand",
    "“There is no gate, no lock, no bolt that you can set upon the freedom of my mind.”|Virginia Woolf ",
    "“The king may rule the kingdom, but it’s the queen who moves the board.”|D.M. Timney",
    "“Your silence will not protect you.”|Audre Lorde ",
    "“A woman is the full circle. Within her is the power to create, nurture and transform.”|Diane Mariechild",
    "“I do not wish women to have power over men; but over themselves.”|Mary Shelley ",
    "“Do not tame the wolf inside you just because you’ve met someone who doesn’t have the courage to handle you.”|Belle Estreller",
    "“If you don’t live your life, then who will?”|Rihanna",
    "“Embrace everything you are as a woman. Even your flaws too. And the things that you want to fix, you make them better.”|Kelly Rowland",
    "“They tried to bury us; they did not know we were the seeds.”|Mexican Proverb",
    "“She is water. Soft enough to offer life, tough enough to drown it away.”|Rupi Kaur",
    "“Here’s to strong women. May we know them. May we be them. May we raise them.|Unknown ",
    "“One isn’t born courageous, one becomes it.”|Marjane Satrapi",
    "“The only way you can grow is to let yourself make mistakes and create contradictions.”|Nikki Giovanni",
    "“Everything is within your power, and your power is within you.”|Janice Trachtman",
    "“There are times in life when, instead of complaining, you do something about your complaints.”|Rita Dove",
    "“Strong women need not declare they can carry all the burdens in life. They just quietly do it and survive with a smile.”|Princess Maleiha Bajunaid Candao",
    "“I did what my conscience told me to do, and you can’t fail if you do that.”|Anita Hill",
    "“When I dare to be powerful, to use my strength in the service of my vision, then it becomes less and less important whether I am afraid.”|Audre Lorde",
    "“Taking care of yourself makes you stronger for everyone in your life … including you.”|Kelly Rudolph",
    "“Your willingness to look at your darkness is what empowers you to change.”|Iyanla Vanzant",
    "“Life is not about waiting for the storms to pass. It’s about learning how to dance in the rain.”|Vivian Greene",
    "“You know, you do need mentors, but in the end, you really just need to believe in yourself.”|Diana Ross",
    "“Don’t let fear or insecurity stop you from trying new things. Believe in yourself. Do what you love. And most importantly, be kind to others, even if you don’t like them.”|Stacy London",
    "“Never underestimate the power of dreams and the influence of the human spirit. We are all the same in this notion: The potential for greatness lives within each of us.”|Wilma Rudolph",
    "“You’re not in competition with other women. You’re in competition with everyone.”|Tina Fey",
    "“You can fall, but you can rise also.”|Angelique Kidjo",
    "“I don’t go by the rule book. I lead from the heart, not the head.”|Princess Diana",
    "“Creating the culture of burnout is the opposite of creating a culture of sustainable creativity.”|Arianna Huffington",
    "“No country can ever truly flourish if it stifles the potential of its women and deprives itself of the contributions of half of its citizens.”|Michelle Obama",
    "“The only safe ship in a storm is leadership.”|Faye Wattleton",
    "“There’s no situation|none|that isn’t improved with a couple of laughs. Everybody needs laughs.”|Julia Louis-Dreyfus",
    "“My best successes came on the heels of failures.”|Barbara Corcoran",
    "“The more you can be authentic, the happier you’re going to be, and life will work itself around that.”|Melinda Gates",
    "“Strategic leaders must not get consumed by the operational and tactical side of their work.”|Stephanie S. Mead",
    "“Whatever anybody says or does, assume positive intent. You will be amazed at how your whole approach to a person or problem becomes very different.”|Indra Nooyi",
    "“The most important words that have helped me in life, when things have gone right or when things have gone wrong, are ‘accept responsibility.'”|Billie Jean King",
    "“Always be a first-rate version of yourself, instead of a second-rate version of somebody else.”|Judy Garland",
    "“Amazing things happen when women help other women.”|Kasia Gospos",
    "“A strong woman builds her own world. She is one who is wise enough to know that it will attract the man she will gladly share it with”|Ellen J. Barrier",
    "“The fastest way to change society is to mobilize the women of the world.”|Charles Malik",
    "“You don’t have to play masculine to be a strong woman.”|Mary Elizabeth Winstead",
    "“Women are the real architects of society.”|Harriet Beecher Stowe",
    "“Look at everything as though you were seeing it either for the first or last time. Then your time on earth will be filled with glory.”|Betty Smith",
    "“One is not born, but rather becomes a woman.”|Simone de Beauvoir",
    "“People think at the end of the day that a man is the only answer [to fulfillment]. Actually a job is better for me.”|Princess Diana",
    "“Once you know who you are, you don’t have to worry anymore.”|Nikki Giovanni",
    "“You are the one that possesses the keys to your being. You carry the passport to your own happiness.”|Diane von Furstenberg",
    "“A strong woman looks a challenge dead in the eye and gives it a wink.”|Gina Carey",
    "“A woman with a voice is by definition a strong woman. But the search to find that voice can be remarkably difficult.”|Melinda Gates",
    "“There were times I was underestimated a lot. It gave me a unique benefit.”|Elaine Welteroth",
    "“I can’t think of any better representation of beauty than someone who is unafraid to be herself.”|Emma Stone",
    "“You have to believe in yourself when no one else does.”|Serena Williams",
    "“Instead of looking at the past, I put myself ahead twenty years and try to look at what I need to do now in order to get there then”|Diana Ross",
    "“Practice creates confidence. Confidence empowers you.”|Simone Biles",
    "“I didn’t get there by wishing for it or hoping for it, but by working for it.”|Estée Lauder",
    "“The question isn’t who is going to let me; it’s who is going to stop me.”|Ayn Rand",
    "“The difference between successful people and others is how long they spend time feeling sorry for themselves.”|Barbara Corcoran",
    "“You can be the lead in your own life.”|Kerry Washington",
    "“You can waste your life drawing lines. Or you can live your life crossing them.”|Shonda Rhimes",
    "“The challenge is not to be perfect…it’s to be whole.”|Jane Fonda",
    "“If you don’t risk anything, you risk even more.”|Erica Jong",
    "“I need to listen well so that I hear what is not said.”|Thuli Madonsela",
    "“You can’t give up! If you give up, you’re like everybody else.”|Chris Evert",
    "“Many receive advice, only the wise profit from it.”|Harper Lee",
    "“A lot of people are afraid to say what they want. That’s why they don’t get what they want.”|Madonna",
    "“A woman is like a diamond: She reaches her full potential under immense amounts of pressure.”|Unknown",
    "“Do one thing every day that scares you.”|Eleanor Roosevelt",
    "“Courage is like a muscle; We strengthen it with use.”|Unknown",
    "“Every woman has the right to be beautiful.”|Elizabeth Arden",
    "“We have to teach our girls that they can reach as high as humanly possible.”|Beyonce",
    "“Always aim high, work hard, and care deeply about what you believe in.”|Hillary Clinton",
    "“You never lose by loving. You always lose by holding back.”|Barbara De Angelis",
    "“All the people who knock me down only inspire me to do better.”|Selena Gomez",
    "“Always concentrate on how far you have come, rather than how far you have left to go. The difference in how easy it seems will amaze you.”|Heidi Johnson",
    "“Beauty begins the moment you decide to be yourself.”|Unknown",
    "“Every time you smile at someone, it is an action of love, a gift to that person, a beautiful thing.”|Mother Teresa",
    "“Don’t be afraid. Be focused. Be determined. Be hopeful. Be empowered.”|Michelle Obama",
    "“‘No’ today doesn’t mean ‘no’ tomorrow.”|Yvonne Orji",
    "“Nothing is impossible; the word itself says ‘I’m possible’!”|Audrey Hepburn",
    "“Let your compassion fuel your passion.”|Achea Redd",
    "“How wrong is it for a woman to expect the man to build the world she wants, rather than to create it herself?”|Anaïs Nin",
    "“You can always find a solution if you try hard enough.”|Lori Greiner",
    "“Step out of the history that is holding you back. Step into the new story you are willing to create.”|Oprah Winfrey",
    "“You can waste your lives drawing lines. Or you can live your life crossing them.”|Shonda Rhimes",
    "“The way we talk to our children becomes their inner voice.”|Peggy O’Mara",
    "“If you don’t like the road you’re walking, start paving another one.”|Dolly Parton",
    "“You can imprison a man, but not an idea. You can exile a man, but not an idea. You can kill a man, but not an idea.”|Benazir Bhutto",
    "“There is no cosmetic for beauty like happiness.”|Maria Mitchell",
    "“Spread love everywhere you go. Let no one ever come to you without leaving happier.”|Mother Teresa",
    "“Always go with the choice that scares you the most, because that’s the one that is going to require the most from you.”|Caroline Myss",
    "“I hope the fathers and mothers of little girls will look at them and say ‘yes, women can.’”|Dilma Rousseff",
    "“Success isn’t about how much money, it’s about the difference you make in people’s lives”|Michelle Obama",
    "“Whatever women do they must do twice as well as men to be thought half as good. Luckily, this is not difficult.”|Charlotte Whitton",
    "“Done is better than perfect.”|Sheryl Sandberg",
    "“I’d rather regret the things I’ve done than regret the things I haven’t done.”|Lucille Ball",
    "“A strong woman is a woman determined to do something others are determined not be done.”|Marge Piercy",
    "“The most difficult thing is the decision to act, the rest is merely tenacity.”|Amelia Earhart",
    "“Take any challenges as a creative opportunity.”|Alexandra Watkins",
  ];

  static List<String> complimentsFemale = [
    "Somehow you get sexier day by day.",
    "You are a dream come to life.",
    "Breathtaking is not enough of a word to describe you.",
    "Your presence warms the coldest heart.",
    "No matter what you encounter, you are always classy.",
    "You make people want to stay wherever your heart is.",
    "You are the manifestation of sweet dreams.",
    "You are alluring.",
    "There’s no way an extremely cute girl like you could exist in this world. But here you are!",
    "You have the smile of someone who knows the big secret of living beautifully. That is so charming.",
    "You’re a gift to those around you.",
    "You are not comparable to a unicorn? It’s because you’re actually real.",
    "You’re really something special.",
    "Girls run the world and you are a prime example of that.",
    "You look great every single time.",
    "Lovely is such an understatement for the perfection that is you.",
    "You do not need makeup. You are already so naturally beautiful.",
    "You have the style of a princess. They’re so smooth and immaculate.",
    "You are like a garden in bloom. It must be because you always look so cool, fresh and lovely.",
    "You look prettier than a picture.",
    "You’ve got a sexy personality.",
    "You are such a ray of sunshine, especially when the days feel so dreary.",
    "Perfection is personified in the lovely embodiment of excellence that is you.",
    "You are the most perfect you there is.",
    "You have the most beautiful, radiant eyes.",
    "You are too adorable.",
    "You look beautiful even when you don’t try.",
    "You look stunning no matter what you wear.",
    "You are tremendously elegant.",
    "Your beauty knows no bound. You are meant to conquer every heart and the universe.",
    "You look mesmerizing.",
    "Your beauty is like the mirror reflection of an angel.",
    "Whoever look into your eyes, they will see kindness and intelligence.",
    "You are the picture of modern beauty: fair, free and strong.",
    "You are as bright as the sun. You warm the hearts of everyone.",
    "You are so gorgeous and that is the least interesting thing about you.",
    "The first thing I noticed about you is your elegance.",
    "You’re even sexy when you’re bossy.",
    "Your flamboyant personality excites everyone.",
    "You were blessed with the perfect face, but your inner beauty is even more perfect.",
    "You are breathtaking in so many ways. People will consider themselves fortunate to know you.",
    "No piece of jewelry can ever hope to match your splendor. You’re the precious treasure.",
    "You are always the most beautiful woman in the room.",
    "If we were in the Middle Ages, he’d fight a dragon for you.",
    "You’re perfect just the way you are. Remember that there’s no one else in the world like you.",
    "Your presence warms the coldest heart.",
    "No matter what you encounter, you are always classy.",
    "You make people want to stay wherever your heart is.",
    "You are the manifestation of sweet dreams.",
    "You are alluring.",
    "There’s no way an extremely cute girl like you could exist in this world. But here you are!",
    "You have the smile of someone who knows the big secret of living beautifully. That is so charming.",
    "You’re a gift to those around you.",
    "You’re really something special.",
    "Girls run the world and you are a prime example of that.",
  ];

  static Map<int, List<String>> complimentsMale = {
    MALE_MUSCULAR: [
      "Your style is undisputed. It's yours and only yours."
          "From the way you look, I can tell that you're really working hard at the gym.",
      "Have you been working out? Your body seems to be in perfect shape.",
      "Your muscles are astonishing.",
      "Truth be told, you could be a fashion model.",
      "You are such a hunk.",
      "Are you sure you have never modeled before?",
      "You look really handsome.",
      "You have such a well-toned body.",
      "You have such big, strong arms.",
      "You seem very athletic.",
      "You are so handsome.",
      "Your have such nice skin.",
      "Wow, you weren't lying when you said you were hitting the gym!",
      "You look way hotter than Brad Pitt.",
      "You are classically handsome.",
      "Your good looks are always a pleasure to see.",
      "Those abs of yours are really nice.",
      "You really look in shape.",
      "How do you manage to look cute and handsome at the same time?",
      "Your muscles are well-defined.",
      "You make sweating look good.",
    ],
    MALE_SELFIE: [
      "Your style is undisputed. It's yours and only yours.",
      "Your hair looks amazing. How do you manage it so well?",
      "Every time I see you, I notice how good you always look.",
      "That color you are wearing looks really good on you.",
      "You have beautiful eyes.",
      "You are quite stylish and polished.",
      "You are looking dapper today.",
      "Truth be told, you could be a fashion model.",
      "I like your hair. It's terrific.",
      "Are you sure you have never modeled before?",
      "You look really handsome.",
      "You are so handsome.",
      "Your have such nice skin.",
      "I love the color of your eyes.",
      "You are so suave.",
      "You are absolutely cuter than Channing Tatum.",
      "You look way hotter than Brad Pitt.",
      "You are classically handsome.",
      "You're an eye candy.",
      "Your good looks are always a pleasure to see.",
      "Even when you've just woken up and your hair is all messy, you still look really good.",
      "You have such impeccable style.",
      "How do you manage to look cute and handsome at the same time?",
    ],
  };

  static List<String> quotesMale = [
    "“Sometimes you climb out of bed in the morning and you think, I’m not going to make it, but you laugh inside - remembering all the times you’ve felt that way.”|Charles Bukowski",
    "“You can't depend on your judgment when your imagination is out of focus.”|Mark Twain",
    "“Every single cell in the human body replaces itself over a period of seven years. That means there’s not even the smallest part of you now that was part of you seven years ago.”|Steven Hall",
    "“Who is the happier man, he who has braved the storm of life and lived, or he who has stayed securely on shore and merely existed?”|Hunter S. Thompson",
    "“Optimism is a perfectly legitimate response to failure.”|Stephen King",
    "“The world only exists in your eyes. You can make it as big or as small as you want.”|F. Scott Fitzgerald",
    "“I may not have gone where I intended to go, but I think I have ended up where I needed to be.”|Douglas Adams",
    "“Life is what happens to us while we are making other plans.”|Allen Saunders",
    "“Today I shall behave as if this is the day I will be remembered.”|Dr. Seuss",
    "“Ever tried. Ever failed. No matter. Try again. Fail again. Fail better.”|Samuel Beckett",
    "“I don't like work— no man does— but I like what is in the work— the chance to find yourself.”|Joseph Conrad",
    "“The world breaks everyone and afterward many are strong at the broken places.”|Ernest Hemingway",
    "“Your life is the fruit of your own doing. You have no one to blame but yourself.”|Joseph Campbell",
    "“Failure is the condiment that gives success its flavor.”|Truman Capote",
    "“We are all in the gutter, but some of us are looking at the stars.”|Oscar Wilde",
    "“Promise me you will not spend so much time treading water and trying to keep your head above the waves that you forget, truly forget, how much you have always loved to swim.”|Tyler Knott Gregson",
    "“It is better to fail in originality than to succeed in imitation. He who has never failed somewhere, that man can not be great. Failure is the true test of greatness.”|Herman Melville",
    "“Act as if what you do makes a difference. It does.”|William James",
    "“Results! Why, man, I have gotten a lot of results! I know several thousand things that won’t work.”|Thomas Edison",
    "“If we worked on the assumption that what is accepted as true really is true, then there would be little hope for advance.”|Orville Wright",
    "“All that was great in the past was ridiculed, condemned, combated, suppressed — only to emerge all the more powerfully, all the more triumphantly from the struggle.”|Nikola Tesla",
    "“Never be the brightest person in the room; then you can’t learn anything.”|James Watson",
    "“A man, as a general rule, owes very little to what he is born with — a man is what he makes of himself.”|Alexander Graham Bell",
    "“When you reach the end of your rope, tie a knot in it and hang on.”|Franklin D. Roosevelt",
    "“Being responsible sometimes means pissing people off.”|Colin Powell",
    "“Do not pray for easy lives, pray to be stronger men.”|John F. Kennedy",
    "“There is no passion to be found playing small—in settling for a life that is less than the one you are capable of living.”|Nelson Mandela",
    "“You will never reach your destination if you stop and throw stones at every dog that barks.”|Winston Churchill",
    "“The future rewards those who press on. I don't have time to feel sorry for myself. I don’t have time to complain. I’m going to press on.”|Barack Obama",
    "“There is nothing impossible to him who will try.”|Alexander the Great",
    "“Faith is taking the first step even when you don’t see the whole staircase.”|Martin Luther King, Jr.",
    "“You miss 100% of the shots you don't take.”|Wayne Gretzky",
    "“If you want to be the best, you have to do things other people aren’t willing to do.”|Michael Phelps",
    "“I like criticism. It makes you strong.”|LeBron James",
    "“I hated every minute of training, but I said, ‘Don’t quit. Suffer now and live the rest of your life as a champion.’”|Muhammad Ali",
    "“Never let the fear of striking out keep you from playing the game.”|Babe Ruth",
    "“Winning isn’t everything, but wanting to win is.”|Vince Lombardi",
    "“There are no traffic jams along the extra mile.”|Roger Staubach",
    "“In life, you’ll have your back up against the wall many times. You might as well get used to it.”|Paul Bryant",
    "“Some people feel the rain, others just get wet.”|Roger Miller",
    "“A man is a success if he gets up in the morning and gets to bed at night, and in between, he does what he wants to do.”|Bob Dylan",
    "“As you get older, the questions come down to about two or three. How long? And what do I do with the time I've got left?”|David Bowie",
    "“I have no education. I have inspiration. If I was educated, I would be a damn fool.”|Bob Marley",
    "“If you put out 150 percent, then you can always expect 100 percent back. That’s what I was always told as a kid, and it’s worked for me so far!”|Justin Timberlake",
    "“I'm not afraid of dying, I’m afraid of not trying.”|Jay-Z",
    "“I wish to begin again on a daily basis. To be born again every day is something that I try to do. And I’m deadly serious about that.”|Bono",
    "“The things that come to those that wait may be the things left by those that got there first.”|Steven Tyler",
    "“Only put off until tomorrow what you are willing to die having left undone.”―Pablo Picasso",
    "“Have no fear of perfection, you’ll never reach it.”|Salvador Dalí",
    "“Some days I can’t get an idea, and I think, ‘Man, I’m just washed up,’ but it’s just a mood.”|Jean-Michel Basquiat",
    "“Do I believe in God? Yes, when I am working.”|Henri Matisse",
    "“We don’t make mistakes, just happy little accidents.”|Bob Ross",
    "“I shut my eyes in order to see.”|Paul Gauguin",
    "“I would rather die of passion than of boredom.”|Vincent Van Gogh",
    "“Nothing is a waste of time if you use the experience wisely.”|Auguste Rodin",
    "“You can't just turn on creativity like a faucet. You have to be in the right mood. What mood is that? Last-minute panic.”|Bill Watterson",
  ];

  static const List<String> labelFemale = [
    "female_bikini_1",
    "female_bikini_2",
    "female_bikini_3",
    "female_ok",
    "female_selfie",
  ];

  static const List<String> labelMale = [
    "male_explicit_1",
    "male_muscular",
    "male_ok",
    "male_selfie",
  ];

  // The int values are the index of the label in the model
  static const int FEMALE_BIKINI_1 = 0;
  static const int FEMALE_BIKINI_2 = 1;
  static const int FEMALE_BIKINI_3 = 2;
  static const int FEMALE_OK = 3;
  static const int FEMALE_SELFIE = 4;

  static const int MALE_EXPLICIT_1 = 0;
  static const int MALE_MUSCULAR = 1;
  static const int MALE_OK = 2;
  static const int MALE_SELFIE = 3;

  // Female negative labels
  static const negFemale = [FEMALE_OK];

  // Female positive labels
  static const posFemale = [
    FEMALE_SELFIE,
    FEMALE_BIKINI_1,
    FEMALE_BIKINI_2,
    FEMALE_BIKINI_3
  ];

  // Male negative labels
  static const negMale = [MALE_OK, MALE_EXPLICIT_1];

  // Male positive labels
  static const posMale = [MALE_SELFIE, MALE_MUSCULAR];

  ///
  /// Given two prediction result, this method determines the person
  /// in the picture if female or male, simlpy by taking the highest
  /// prediction value into consideration
  ///
  static bool? isFemale(List predictionFemale, List predictionMale) {
    return predictionFemale[0]['confidence'] > predictionMale[0]['confidence'];
  }

  static Map<String, dynamic> detectPerson(List<dynamic>? detections) {
    Map<String, dynamic> detectionResult = {
      "model": "object_detection",
      "score": "0",
      "index": null,
      "label": null,
      "compliment": "I am sorry but something went wrong! Please try again 😔",
      "status": "error",
    };

    if (detections == null) {
      return detectionResult;
    }

    for (int i = 0; i < detections.length; i++) {
      Map<dynamic, dynamic> detection = detections[i];
      if (!detection.containsKey("detectedClass") ||
          detection["detectedClass"] != "person") {
        continue;
      }

      detectionResult["score"] = detection["confidenceInClass"].toString();
      detectionResult["status"] = "success";
      detectionResult["label"] = detection["detectedClass"];
      return detectionResult;
    }

    detectionResult["compliment"] =
        "Whoa! Look like your are invisible. Because I could not find you in the picture. Please tell me how did you do it 😉";

    return detectionResult;
  }

  static Map<String, dynamic> calculateFinalPrediction(
    List predictionFemale,
    List? predictionMale,
  ) {
    Map<String, dynamic> femaleResult = {
      "model": "beauticator",
      "score": 0,
      "index": null,
      "label": null,
      "compliment": null,
      "status": "success",
    };

    // Sample data for predictionFemale/predictionMale
    // [
    //  {confidence: 0.3765697777271271, index: 2, label: male_ok},
    //  {confidence: 0.34563159942626953, index: 3, label: male_selfie},
    //  {confidence: 0.22297058999538422, index: 1, label: male_muscular},
    //  {confidence: 0.05482800677418709, index: 0, label: male_explicit_1}
    // ]

    try {
      for (Map<dynamic, dynamic>? prediction in predictionFemale) {
        if (posFemale.contains(prediction!['index'])) {
          // Top most prediction is a positive class
          femaleResult['score'] += prediction['confidence'];
          if (femaleResult['index'] == null) {
            femaleResult['index'] = prediction['index'];
            femaleResult['label'] = prediction['label'];
            complimentsFemale.removeWhere((String item) {
              return item.length > 115;
            });
            complimentsFemale.shuffle();
            femaleResult['compliment'] = complimentsFemale[0];
          }
        } else {
          // Top most prediction is ok class, if not score will already have a value
          if (femaleResult['score'] == 0) {
            femaleResult['score'] = 1 - prediction['confidence'];
            femaleResult['index'] = prediction['index'];
            femaleResult['label'] = prediction['label'];

            quotesFemale.removeWhere((String item) {
              return item.length > 115;
            });
            quotesFemale.shuffle();

            // Format the quote
            List<String> quote = quotesFemale[0].split("|");
            if (quote.length == 2) {
              femaleResult['compliment'] = quote[0] + " - " + quote[1];
            }

            // Break the loop
            break;
          }
        }
      }
    } catch (e, stacktrace) {
      Sentry.captureException(e, stackTrace: stacktrace);
    }

    Map<String, dynamic> maleResult = {
      "model": "beauticator",
      "score": 0,
      "index": null,
      "label": null,
      "compliment": null,
      "status": "success",
    };

    if (predictionMale != null) {
      try {
        for (Map<dynamic, dynamic>? prediction in predictionMale) {
          if (posMale.contains(prediction!['index'])) {
            maleResult['score'] += prediction['confidence'];
            if (maleResult['index'] == null) {
              maleResult['index'] = prediction['index'];
              maleResult['label'] = prediction['label'];
              if (complimentsMale.containsKey(maleResult['index'])) {
                complimentsMale[maleResult['index']]!
                    .removeWhere((String item) {
                  return item.length > 115;
                });
                complimentsMale[maleResult['index']]!.shuffle();
                maleResult['compliment'] =
                    complimentsMale[maleResult['index']]![0];
              }
            }
          } else {
            // Top most prediction is ok class, if not score will already have a value
            if (maleResult['score'] == 0) {
              maleResult['score'] = 1 - prediction['confidence'];
              maleResult['index'] = prediction['index'];
              maleResult['label'] = prediction['label'];

              quotesMale.removeWhere((String item) {
                return item.length > 115;
              });
              quotesMale.shuffle();

              // Format the quote
              List<String> quote = quotesMale[0].split("|");
              if (quote.length == 2) {
                maleResult['compliment'] = quote[0] + " - " + quote[1];
              }

              // Break the loop
              break;
            }
          }
        }
      } catch (e, stacktrace) {
        Sentry.captureException(e, stackTrace: stacktrace);
      }
    }

    Map<String, dynamic> finalResult;
    if (maleResult['score'] > femaleResult['score']) {
      finalResult = maleResult;
    } else {
      finalResult = femaleResult;
    }
    // if (predictionMale[0]['confidence'] > predictionFemale[0]['confidence']) {
    //   finalResult = maleResult;
    // } else {
    //   finalResult = femaleResult;
    // }

    // TODO sometimes the compliments are missing. To avoid any error, just add
    // a default compliment in such cases.
    if (finalResult['compliment'] == null || finalResult['compliment'] == "") {
      finalResult['compliment'] = "You look good today.";
    }

    finalResult['score'] =
        AppUtil.formatPredictionPercentage(finalResult['score']);

    return finalResult;
  }
}

class User {
  int? uid;
  String? firstname;
  String? lastname;
  String? email;
  String? apiKey;
  String? token;
  bool isLoggedIn = false;
  String? gender;

  User();

  User.fromJson(Map<String, dynamic> jsonData) {
    this.uid = jsonData['id'] != null ? jsonData['id'] : null;
    this.firstname =
        jsonData['firstname'] != null ? jsonData['firsname'] : null;
    this.lastname = jsonData['lastname'] != null ? jsonData['lastname'] : null;
    this.email = jsonData['email'] != null ? jsonData['email'] : null;
    this.apiKey = jsonData['api_key'] != null ? jsonData['api_key'] : null;
    this.token = jsonData['token'] != null ? jsonData['token'] : null;
  }

  String toString() {
    return jsonEncode({
      "uid": this.uid,
      "firstname": this.firstname,
      "lastname": this.lastname,
      "email": this.email,
      "apiKey": this.apiKey,
      "token": this.token,
      "isLoggedIn": this.isLoggedIn,
    });
  }

  void destroy() {
    this.uid = null;
    this.firstname = null;
    this.lastname = null;
    this.email = null;
    this.apiKey = null;
    this.token = null;
    this.isLoggedIn = false;
  }
}

class Category {
  int? id;
  String? name;
  String? slug;
  int? isNew;

  Category({this.id, this.name, this.slug, this.isNew});

  Category.fromJson(Map<String, dynamic> jsonData) {
    this.id = jsonData['id'] != null ? jsonData['id'] : null;
    this.name = jsonData['name'] != null ? jsonData['name'] : null;
    this.slug = jsonData['slug'] != null ? jsonData['slug'] : null;
    this.isNew = jsonData['is_new'] != null ? jsonData['is_new'] : null;
  }

  dynamic toJson() {
    return {
      "id": this.id,
      "name": this.name,
      "slug": this.slug,
      "isNew": this.isNew
    };
  }

  String toString() {
    return jsonEncode(this.toJson());
  }
}

class Joke {
  int? id;
  String? title;
  String? joke;
  int? isLiked;
  int? isDisliked;
  int? likeCount;
  int? dislikeCount;
  Category? category;

  Joke(
      {this.id,
      this.title,
      this.joke,
      this.isLiked,
      this.isDisliked,
      this.likeCount,
      this.dislikeCount,
      this.category});

  Joke.fromJson(Map<String, dynamic> jsonData) {
    this.id = jsonData['id'] != null ? jsonData['id'] : null;
    this.title = jsonData['title'] != null ? jsonData['title'] : null;
    this.joke = jsonData['joke'] != null ? jsonData['joke'] : null;
    this.isLiked = jsonData['is_liked'] != null ? jsonData['is_liked'] : null;
    this.isDisliked =
        jsonData['is_disliked'] != null ? jsonData['is_disliked'] : null;
    this.likeCount =
        jsonData['like_count'] != null ? jsonData['like_count'] : null;
    this.dislikeCount =
        jsonData['dislike_count'] != null ? jsonData['dislike_count'] : null;
    this.category =
        jsonData['dcategory'] != null ? jsonData['dcategory'] : null;
  }

  dynamic toJson() {
    return {
      "id": this.id,
      "title": this.title,
      "joke": this.joke,
      "isLiked": this.isLiked,
      "isDisliked": this.isDisliked,
      "likeCount": this.likeCount,
      "dislikeCount": this.dislikeCount,
      "category": this.category!.toJson()
    };
  }

  String toString() {
    return jsonEncode(this.toJson());
  }
}

///
/// A static class to identify page ids
/// which also relates them to drawmer menu.
///
class PageID {
  static const HOME_PAGE = 0;
  static const LIKED_PAGE = 1;
  static const SETTINGS_PAGE = 101;
}

class PageTitle {
  static const titles = {
    PageID.HOME_PAGE: "Jokes in Pocket",
    PageID.SETTINGS_PAGE: "Settings",
  };

  static String? getTitle(int pageId) {
    if (titles.containsKey(pageId)) {
      return titles[pageId];
    }

    return "";
  }
}
