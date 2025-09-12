% ----------------------------------------------------------------------------
% Szablon sprawozdania zbliżony do formatu pracy dyplomowej

\NeedsTeXFormat{LaTeX2e}
\LoadClass[a4paper,11pt,twoside,openright]{book}

\RequirePackage{iftex}
\ifPDFTeX
    \let\strcmp\pdfstrcmp
    \let\XeLaTeX\LaTeX
\fi

% -------------------------------------------------------------------
% Zdefiniowanie parametru klasy
% -------------------------------------------------------------------
\RequirePackage{kvoptions}
\SetupKeyvalOptions{family=sprawozdanie.cls, prefix=pw}
\DeclareStringOption[ind]{typ}

\ProcessKeyvalOptions*
\newcommand{\locallang}{PL}


% -------------------------------------------------------------------
% Wykaz symboli i skrótów
% Pakiet musi być wczytany przed mathspec
% -------------------------------------------------------------------
\RequirePackage[acronym,symbols,nopostdot]{glossaries}
\setglossarysection{section}
\makeglossaries
%\loadglsentries{glossary}
\newcommand{\acronymstitle}{Wykaz skrótów i symboli}


% -------------------------------------------------------------------
% Krój pisma w XeLaTeX
% Zalecane: krój bezszeryfowy (sfdefault)
% Symbole matematyczne
% Specyfikacja kroju pisma
% Lista krojów pisma (aka "czcionek") w Overleaf:
% https://www.overleaf.com/learn/latex/Questions/Which%20OTF%20or%20TTF%20fonts%20are%20supported%20via%20fontspec%3F
% Lista krojów typowo dostępnych w LaTeX:
% https://tug.org/FontCatalogue/
% -------------------------------------------------------------------
\RequirePackage{amsfonts}
\RequirePackage{amsmath}
\RequirePackage{amssymb}
\RequirePackage{amsthm}
\RequirePackage{esint}
%\RequirePackage[version=4]{mhchem}
\ifXeTeX
    \RequirePackage{mathspec} % wczytuje również fontspec
    \setmainfont{Latin Modern Roman}
    \setromanfont{Latin Modern Roman}
    \setsansfont{Latin Modern Sans}
    \setmonofont{Latin Modern Mono}
    \setmathrm{Latin Modern Math}
    \setmathfont(Digits,Latin)[Scale=MatchLowercase]{Latin Modern Math}
\else
    \RequirePackage{lmodern}
    \renewcommand*\familydefault{\sfdefault}
    \RequirePackage[T1]{fontenc}
\fi
\renewcommand{\familydefault}{\sfdefault}


\usepackage{float} % witek- do pozycjonowania rysunków
\usepackage{xurl} %witek - do poprawnego wyswietlania dlugich adresow

\usepackage{tikz}%przesunięcie rysunku PW
\usepackage{booktabs}

% -------------------------------------------------------------------
% Podstawowa konfiguracja XeLaTeX
% -------------------------------------------------------------------
\ifXeTeX
    \RequirePackage{xltxtra}
\fi

% -------------------------------------------------------------------
% Lokalizacja XeLaTeX % PL-EN
% Musi być wczytana na początku
% -------------------------------------------------------------------
\ifXeTeX
    \RequirePackage{polyglossia}
    \ifnum\strcmp{\locallang}{PL} = 0 
        \setdefaultlanguage{polish}
    \else
        \setdefaultlanguage{english}
    \fi
    \setotherlanguage{polish}
    \setotherlanguage{english}
    \setotherlanguage{latin}
    %\selectlanguage{english}
    %\selectlanguage{polish}
\else
    \RequirePackage[MeX]{polski}
    \ifnum\strcmp{\locallang}{PL} = 0 
        \RequirePackage[latin,english,polish]{babel}
        \selectlanguage{polish}
    \else
        \RequirePackage[latin,polish,english]{babel}
        \selectlanguage{english}
    \fi
    \RequirePackage[utf8]{inputenc}
    \DeclareUnicodeCharacter{00B0}{$^{\circ}$}
    \DeclareUnicodeCharacter{00D7}{x}
\fi

% -------------------------------------------------------------------
% Wymiary strony
% Zalecane:
%   margines wewnętrzny 30 mm,
%   margines zewnętrzny 20 mm,
%   marginesy górny i dolny 20 mm
% -------------------------------------------------------------------
\RequirePackage[a4paper,
    includehead,
    includefoot,
    inner=30mm,
    outer=20mm,
    vmargin=25mm]
{geometry}
% Do debugowania wymiarów
%\RequirePackage{showframe}

% -------------------------------------------------------------------
% Odstęp międzywierszowy
% Zalecane: interlinia 1,15
% -------------------------------------------------------------------
\RequirePackage{setspace}
% -------------------------------------------------------------------
% Alternatywnie supergęsty tekst: lineskip 12 pt gdy stopień pisma 12 pt
%\setstretch{0.8333333} % bo LaTeX ma defaultowy współczynnik 1.2
% -------------------------------------------------------------------
% Interlinia 1,15 (0.83333 * 1.15)
%\setstretch{0.9583}
% -------------------------------------------------------------------
% Alternatywnie interlinia 1.2*stopień pisma (standard w LaTeX)
%\singlespacing % == \setstretch{1.0}
% -------------------------------------------------------------------
% Alternatywnie superzłoty podział (0.83333 * 1.46557)
\setstretch{1.2213}
% -------------------------------------------------------------------
% Alternatywnie interlinia 1.5
%\onehalfspacing % == \setstretch{1.25} 1.25*1.2=1.5
% -------------------------------------------------------------------
% Alternatywnie złoty podział (odstęp 1.618):
%\setstretch{1.348333}
% -------------------------------------------------------------------
% Alternatywnie podwójna interlinia
%\doublespacing

% -------------------------------------------------------------------
% Nagłówki i stopki stron
% Wymagane: numery stron w zewnętrznych,
% dolnych narożnikach.
% -------------------------------------------------------------------
\RequirePackage{fancyhdr}
\fancyhf{}
\fancypagestyle{plain}{ %
    \fancyhf{}
    \renewcommand{\headrulewidth}{0pt}
    \renewcommand{\footrulewidth}{0pt}
    \fancyfoot[RO,LE]{\thepage}
}
\fancypagestyle{headings}{
    \fancyhf{}
    \renewcommand{\headrulewidth}{1pt}
    \fancyheadoffset{0cm}
    \fancyhead[LE]{\textit{\nouppercase{\leftmark}}}
    \fancyhead[RO]{\textit{\nouppercase{\rightmark}}}
    \fancyfoot[RO,LE]{\thepage}
    \renewcommand{\footrulewidth}{0pt}
    \setlength{\headheight}{16pt}
}
\pagestyle{headings}

% -------------------------------------------------------------------
% Puste strony niech będą naprawdę puste
% -------------------------------------------------------------------
\RequirePackage{emptypage}

% -------------------------------------------------------------------
% Formatowanie akapitów
% Do wyboru: akapit z wcięciem 0,5 cm
% ALBO bez wcięcia z odstępem 4 [?] przed akapitem
% Uwaga: pierwszy akapit rozdziału zawsze jest bez
% wcięcia i jest to prawidłowe, zgodne z zasadami 
% typografii.
% -------------------------------------------------------------------
% Rozwiązanie 1:
\setlength{\parindent}{0.5cm}
\setlength{\parskip}{0em}
% Rozwiązanie 2:
%\setlength{\parindent}{0pt}
%\setlength{\parskip}{4mm}

% -------------------------------------------------------------------
% Odwołania do źródeł (bibliografia)
% Do wyboru: styl numeracyjny wg normy PN (?)
% ALBO styl harwardzki
% -------------------------------------------------------------------
\RequirePackage[backend=biber,
        style=ieee,     % styl numeryczny IEEE prawie jak PN
        sorting=nyt,    % sortowanie spisu po nazwiskach
        citestyle=numeric-comp, % kompaktowe odnośniki numeryczne typu [21-23]
        dashed=false % witek pełne nazwisko zamiast kreski przy powtórzeniach
    ]{biblatex}
\addbibresource{bibliografia.bib}
\DeclareNameAlias{default}{family-given} % nazwisko na początku
\newcommand{\bibliografia}{
    \cleardoublepage
    \phantomsection
    \addcontentsline{toc}{chapter}{\refname}
    {
        \sloppy
        \printbibliography
    }
}
% -------------------------------------------------------------------
% Alternatywa - styl harwardzki:
% -------------------------------------------------------------------
%\RequirePackage{natbib}
%\bibliographystyle{agsm}
%\newcommand{\bibliografia}{
%        \bibliography{EE-dyplom.bib}
%}

% -------------------------------------------------------------------
% Żeby spis treści zawierał to co trzeba
% -------------------------------------------------------------------
\RequirePackage[nottoc]{tocbibind}

% -------------------------------------------------------------------
% Numeracja tabel i rysunków
% Do wyboru: ciągła w całej pracy
% ALBO kolejna w rozdziałach
% -------------------------------------------------------------------
% Rozwiązanie 1: ciągła w pracy
\RequirePackage{chngcntr}
\counterwithout{figure}{chapter}
\counterwithout{table}{chapter}
\counterwithout{equation}{chapter}
% Rozwiązanie 2: kolejna w rozdziałach
% To standard - wystarczy zakomentować powyższe

% -------------------------------------------------------------------
% Tytuły tabel i podpisy rysunków
% Zalecenie: 9 pt, "justowany do lewej strony" (?)
% -------------------------------------------------------------------
% Gdy główny stopień pisma to 11 pt wtedy footnotesize daje 9 pt 
%\RequirePackage[format=plain, labelfont=bf, labelsep=period, 
%            font=footnotesize, justification=RaggedRight]
%        {caption}
% Alternatywnie: 10 pt gdy główny to 11 pt i 11 pt gdy główny to 12 pt
\RequirePackage[format=plain, labelfont=bf, labelsep=period,
            font=small, justification=justified]
        {caption}
\RequirePackage{subcaption}


% Ustawienia typografii

% -------------------------------------------------------------------
% Kontrola wdów i sierot
% -------------------------------------------------------------------
\widowpenalty 20000
\clubpenalty 20000
\raggedbottom

% -------------------------------------------------------------------
% Przenoszenie wyrazów do nowej linii
% -------------------------------------------------------------------
\pretolerance 1000
\hyphenpenalty 1000
\tolerance 2000
\emergencystretch .618em
\righthyphenmin 4
\lefthyphenmin 4

% -------------------------------------------------------------------
% Znaki cytowania % PL-EN
% -------------------------------------------------------------------
\RequirePackage{csquotes}
\setquotestyle[guillemets]{polish}

% -------------------------------------------------------------------
% Klikalne linki
% -------------------------------------------------------------------
\RequirePackage{hyperref}
\hypersetup{ % Na bazie https://en.wikibooks.org/wiki/LaTeX/Hyperlinks
%    bookmarks=true,         % show bookmarks bar? FIXME
    unicode=true,           % non-Latin characters in Acrobat’s bookmarks
    pdftoolbar=true,        % show Acrobat’s toolbar?
    pdfmenubar=true,        % show Acrobat’s menu?
    pdffitwindow=false,     % window fit to page when opened
    pdfstartview={FitH},    % fits the width of the page to the window
%    pdfsubject={}, % subject of the document
%    pdfkeywords={}, % list of keywords
    linktoc=all,            % defines which part of an entry in the table 
                            %of contents is made into a link (none,section,page,all)
    pdfnewwindow=true,      % links in new PDF window
    colorlinks=true,        % false: boxed links; true: colored links
    linkcolor=EEBlueDark,   % color of internal links (change box color with linkbordercolor)
    citecolor=EEBlueDark,   % color of links to bibliography
    filecolor=EEBlueDark,   % color of file links
    urlcolor=EEBlueDark,    % color of external links
    linkbordercolor={1 0 0},     % color of frame around internal links (if colorlinks=false)
    citebordercolor={0 1 0},     % color of frame around citations
    urlbordercolor={0 1 1},     % color of frame around URL links 
}

% -------------------------------------------------------------------
% Wypełniacze do testowania typografii
% -------------------------------------------------------------------
\RequirePackage{lipsum}
\RequirePackage{bredzenie}

% -------------------------------------------------------------------
% Formatowanie tabel
% -------------------------------------------------------------------
\RequirePackage{multirow}
\RequirePackage{multicol}
\RequirePackage{longtable}
\RequirePackage{colortbl}

% -------------------------------------------------------------------
% Kolory
% -------------------------------------------------------------------
\RequirePackage[usenames,dvipsnames]{xcolor}
\definecolor{mysamplecolor}{rgb}{0.123, 0.456, 0.789}

\definecolor{EEBlue}{cmyk}{0.50, 0.30, 0, 0}            % #8ba5d3 
\definecolor{EEBlueLight}{cmyk}{0.14, 0.04, 0.03, 0}    % #e2ecf8
\definecolor{EEBlueDark}{cmyk}{0.73, 0.55, 0.35, 0.32}  % #45536a
% Uzupełniający dla EEBlue - pomarańczowy
\definecolor{EEOrange}{cmyk}{0.02, 0.41, 0.94, 0}       % #f6a307
% Uzupełniające bliskie dla EEBlue, 10 stopni na kole barw
\definecolor{EETangerine}{RGB}{255, 119, 0}
\definecolor{EEGold}{RGB}{255, 209, 0}
\definecolor{EEAzure}{RGB}{0, 136, 255}
\definecolor{EEUltramarine}{RGB}{0, 46, 255}

% -------------------------------------------------------------------
% Ścieżki do grafik
% -------------------------------------------------------------------
\RequirePackage{graphicx}
\graphicspath{{rysunki/}}

% -------------------------------------------------------------------
% Listingi programów
% -------------------------------------------------------------------
\RequirePackage{listings}
\lstdefinestyle{EEStyle}{
    backgroundcolor=\color{white},
    commentstyle=\color{EEBlueDark},
    keywordstyle=\bfseries\color{EEUltramarine},
    numberstyle=\tiny\color{EEBlue},
    stringstyle=\color{EETangerine},
    basicstyle=\ttfamily\small,
    breakatwhitespace=false,
    breaklines=true,
    captionpos=b,
    keepspaces=true,
    numbers=left,
    firstnumber=1, % 2
    stepnumber=1,  % 5
    numbersep=5pt,
    showspaces=false,
    showstringspaces=false,
    showtabs=false,
    tabsize=2,
    frame=lB,
    frameround=tttt,
    literate=
      {ą}{{\k a}}1 {ć}{{\'c}}1 {ę}{{\k e}}1 {ł}{{\l}}1 {ń}{{\'n}}1
      {ó}{{\'o}}1 {ś}{{\'s}}1 {ź}{{\'z}}1 {ż}{{\.z}}1
      {Ą}{{\k A}}1 {Ć}{{\'C}}1 {Ę}{{\k E}}1 {Ł}{{\L}}1 {Ń}{{\'N}}1
      {Ó}{{\'O}}1 {Ś}{{\'S}}1 {Ź}{{\'Z}}1 {Ż}{{\.Z}}1 {–}{{-}}1,
    inputpath=kod %witek
}
\lstset{style=EEStyle}
\renewcommand{\lstlistingname}{Fragment kodu}

% -------------------------------------------------------------------
% Ozdobniki ścieżek plików, menu i klawiszy
% -------------------------------------------------------------------
\RequirePackage[os=win]{menukeys}
\renewmenumacro{\menu}[>]{roundedmenus}
\renewmenumacro{\directory}{pathswithfolder}
\renewmenumacro{\keys}{shadowedroundedkeys}

% -------------------------------------------------------------------
% Dodatki
% -------------------------------------------------------------------
\RequirePackage{etoolbox}
%\RequirePackage[titletoc]{appendix}
\newcommand{\appendiceslisttitle}{Spis załączników}
\newcommand{\appendixprefix}{Załącznik}

\renewcommand{\appendixname}{\appendixprefix}
\let\appendixname\appendixprefix

\RequirePackage{enumitem}
\newlength\docparskip
\setlength{\docparskip}{\parskip}
\setlist[itemize,1]{nosep,
        label=$\bullet$,    % ustawiony krój ma kwadratowe kropki
}
\setlist[itemize,2]{nosep,label=--}
\setlist[itemize,3]{nosep,label=-}
\setlist[itemize,4]{nosep,label=$\cdot$}
%\setlist[description]{font=\normalfont, labelwidth=3em}



% STRONA TYTUŁOWA

\newcommand{\semestr}[1]{
    \newcommand{\@semestr}{#1}
}
\newcommand{\stopien}[1]{
    \newcommand{\@stopien}{#1}
}
\newcommand{\kierunek}[1]{
    \newcommand{\@kierunek}{#1}
}
\newcommand{\tytul}[1]{
    \newcommand{\@tytul}{#1}
}
\newcommand{\promotor}[1]{
    \newcommand{\@promotor}{#1}
}
\newcommand{\tytulangielski}[1]{
    \newcommand{\@tytulangielski}{#1}
}
\newcommand{\longdate}[1]{
    \newcommand{\@longdate}{#1}
}
\newcommand{\logo}[1]{
    \newcommand{\@logo}{#1}
}

\newcommand{\autorA}[1]{
   \newcommand{\@autorA}{#1}
}
\newcommand{\autorB}[1]{
   \newcommand{\@autorB}{#1}
}
\newcommand{\autorC}[1]{
   \newcommand{\@autorC}{#1}
}
\newcommand{\autorD}[1]{
   \newcommand{\@autorD}{#1}
}
\newcommand{\autorE}[1]{
   \newcommand{\@autorE}{#1}
}
\newcommand{\autorF}[1]{
   \newcommand{\@autorF}{#1}
}



\let\oldmaketitle\maketitle
\renewcommand{\maketitle}{
    \linespread{1.15}

    \thispagestyle{empty}
    \begin{center}
    \begin{tikzpicture}[remember picture, overlay]
    \node[anchor=north, xshift=0cm, yshift=-1cm] at (current page.north) {
        \includegraphics[width=0.8\paperwidth]{rysunki/logo.png}
    };
\end{tikzpicture}

        \vskip 1em
        \LARGE Projekt
        \ifnum\strcmp{\pwtyp}{ind} = 0
        indywidualny
        \fi
        \ifnum\strcmp{\pwtyp}{zesp} = 0
        zespołowy
        \fi
        na kierunku 
        \@kierunek
        \vskip 1em
        \huge \@tytul
        \vskip 1em
        %\includegraphics[width=.6\textwidth]%{rysunki/rysunek_tytulowy.png}
        \@logo
        \vskip 1em
        \Large 
        zrealizowany na \@semestr. semestrze studiów \@stopien\ stopnia \\
        

        \@autorA \\
        \ifdefempty{\@autorB}{}{
        \@autorB\\
        }
        \ifdefempty{\@autorC}{}{
        \@autorC\\
        }
        \ifdefempty{\@autorD}{}{
        \@autorD\\
        }
        \ifdefempty{\@autorE}{}{
        \@autorE\\
        }
        \ifdefempty{\@autorF}{}{
        \@autorF\\
        }
        \vfill
        Data wykonania: \@date\ roku\\
        Prowadzący: \@promotor
        
        
    \end{center}
}

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% streszczenie, abstract
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
\newcommand{\streszczeniepracy}[1]{
    \newcommand{\@streszczeniepracy}{#1}
}

\newcommand{\thesisabstract}[1]{
    \newcommand{\@thesisabstract}{#1}
}

% Streszczenie polskie
\newcommand{\stronastreszczenia}{
    \cleardoublepage
    \thispagestyle{empty}
    \begin{center}
        \textbf{\large\@tytul}

        \textbf{Streszczenie}
    \end{center}
    \@streszczeniepracy   
}
% Abstract angielski
\newcommand{\abstractpage}{
    \begin{center}
        \textbf{\large\@tytulangielski}
        
         \textbf{Abstract}
    \end{center}
    \@thesisabstract
    \cleardoublepage
}


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Jedno polecenie - kombajn stron początkowych
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
\AtBeginDocument{\addtocontents{toc}{\protect\thispagestyle{empty}}} 
\newcommand{\frontpages}{
    \counterwithout{lstlisting}{chapter} % hack niestety
    \pagestyle{empty}
    \maketitle
    \stronastreszczenia
    \addtocontents{toc}{\protect{\pdfbookmark[0]{\contentsname}{toc}}} %witek - zakładka do spisu treści w PDFie
    \tableofcontents
    \cleardoublepage
    \mainmatter %witek numerowanie od rozdz. 1
    \pagestyle{headings}
}



%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Załączniki i ich lista
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%\newcounter{easyappendix}[chapter]
%\newenvironment{easyappendix}[1]{
%    \cleardoublepage
%    \refstepcounter{easyappendix}
%    \addcontentsline{app}{chapter}{\hspace{1em}\theeasyappendix\hspace{1em} #1\dotfill}
 %   \par\bigskip
    %\Huge{\textbf{\appendixname~\theeasyappendix}}
    %\par\medskip
    %\Huge{\textbf{#1}}
    %\par\bigskip
    %\normalsize
%}{}
%\newcommand\zalaczniki{
%    \let\appendixname\appendixprefix
%    \chapter*{\appendiceslisttitle}
%    \addcontentsline{toc}{chapter}{\appendiceslisttitle}
%    \@starttoc{app}
%    \input{załączniki}
%}

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Jedno polecenie - kombajn stron końcowych (bez bibliografii)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
\newcommand{\tailpages}{
    \appendix
    \include{załączniki}
}
