module Card exposing
    ( Card
    , Rank(..)
    , Suit(..)
    , allSuits
    , new
    , newDeck
    , suitToGlyph
    , viewCard
    , viewCardBack
    )

import Html
import Html.Attributes exposing (class)



-- TYPES


type Suit
    = Spades
    | Clubs
    | Diamonds
    | Hearts


type Rank
    = Ace
    | Two
    | Three
    | Four
    | Five
    | Six
    | Seven
    | Eight
    | Nine
    | Ten
    | Jack
    | Queen
    | King


type Card
    = Card
        { rank : Rank
        , suit : Suit
        }


type SuitColor
    = Red
    | Black



-- CONSTRUCTORS & HELPERS


new : Suit -> Rank -> Card
new suit rank =
    Card
        { suit = suit
        , rank = rank
        }


getSuit : Card -> Suit
getSuit (Card card) =
    card.suit


getRank : Card -> Rank
getRank (Card card) =
    card.rank


getRankValue : Rank -> Int
getRankValue rank =
    case rank of
        Ace ->
            1

        Two ->
            2

        Three ->
            3

        Four ->
            4

        Five ->
            5

        Six ->
            6

        Seven ->
            7

        Eight ->
            8

        Nine ->
            9

        Ten ->
            10

        Jack ->
            11

        Queen ->
            12

        King ->
            13


getCardRankValue : Card -> Int
getCardRankValue (Card card) =
    getRankValue card.rank


getPreviousRank : Rank -> Maybe Rank
getPreviousRank rank =
    case rank of
        Ace ->
            Nothing

        Two ->
            Just Ace

        Three ->
            Just Two

        Four ->
            Just Three

        Five ->
            Just Four

        Six ->
            Just Five

        Seven ->
            Just Six

        Eight ->
            Just Seven

        Nine ->
            Just Eight

        Ten ->
            Just Nine

        Jack ->
            Just Ten

        Queen ->
            Just Jack

        King ->
            Just Queen


getPreviousCardRank : Card -> Maybe Rank
getPreviousCardRank (Card card) =
    getPreviousRank card.rank


suitToColor : Suit -> SuitColor
suitToColor suit =
    case suit of
        Spades ->
            Black

        Clubs ->
            Black

        Diamonds ->
            Red

        Hearts ->
            Red


suitToGlyph : Suit -> String
suitToGlyph suit =
    case suit of
        Spades ->
            "♠"

        Clubs ->
            "♣"

        Diamonds ->
            "♦"

        Hearts ->
            "♥"



-- DECK BUILDING


allSuits : List Suit
allSuits =
    [ Spades, Clubs, Diamonds, Hearts ]


allRanks : List Rank
allRanks =
    [ Ace
    , Two
    , Three
    , Four
    , Five
    , Six
    , Seven
    , Eight
    , Nine
    , Ten
    , Jack
    , Queen
    , King
    ]


cardsForSuit : Suit -> List Card
cardsForSuit suit =
    List.map (new suit) allRanks


newDeck : List Card
newDeck =
    List.concatMap cardsForSuit allSuits



-- DISPLAY


cardToString : Card -> String
cardToString card =
    {- The playing card unicode characters are arranged in a grid, so we can
       map suits and ranks to code points programmatically
    -}
    0x0001F0A0
        + suitOffset (getSuit card)
        + rankOffset (getCardRankValue card)
        |> Char.fromCode
        |> String.fromChar


suitOffset : Suit -> Int
suitOffset suit =
    case suit of
        Spades ->
            0x00

        Hearts ->
            0x10

        Diamonds ->
            0x20

        Clubs ->
            0x30


rankOffset : Int -> Int
rankOffset rank =
    if rank >= 12 then
        -- Skip the Knight at offset 12
        rank + 1

    else
        rank


suitToColorClass : Suit -> String
suitToColorClass suit =
    case suitToColor suit of
        Black ->
            "playing-card--black"

        Red ->
            "playing-card--red"


viewCardBack : Html.Html msg
viewCardBack =
    Html.div
        [ class "playing-card playing-card--faceDown"
        ]
        [ Html.span
            [ class "playing-card__glyph"
            ]
            [ Html.text "🂠"
            ]
        ]


viewCard : Card -> Html.Html msg
viewCard card =
    Html.div
        [ class ("playing-card " ++ suitToColorClass (getSuit card)) ]
        [ Html.span
            [ class "playing-card__glyph"
            ]
            [ Html.text (cardToString card)
            ]
        ]
