module Game exposing
    ( Foundations
    , Game
    , Tableau
    , newGame
    , viewGame
    )

import Card
import Html
import Html.Attributes exposing (class, classList, id, style)



-- TYPES


{-| Each foundation column is a stack of ordered cards, all with the same
suit. All we really need, then, is the rank of the card on top if the
foundation isn't empty.
-}
type alias Foundation =
    Maybe Card.Rank


type alias Foundations =
    { spades : Foundation
    , hearts : Foundation
    , diamonds : Foundation
    , clubs : Foundation
    }


{-| Tableau columns can have a stack of face down cards. On top of this
stack, there can be a run of cards ordered by rank with alternating
colors.

Players only directly interact with the face up cards, so maintaining
two separate lists simplifies things quite a bit.

Note: The top card is always the _head_ of the list.

-}
type alias TableauColumn =
    { faceUp : List Card.Card
    , faceDown : List Card.Card
    }


{-| There are exactly seven tableau columns. We give each an explicit
column ID so we never have to deal with validating a numeric index.
-}
type TableauColumnId
    = First
    | Second
    | Third
    | Fourth
    | Fifth
    | Sixth
    | Seventh


type Tableau
    = Tableau
        { first : TableauColumn
        , second : TableauColumn
        , third : TableauColumn
        , fourth : TableauColumn
        , fifth : TableauColumn
        , sixth : TableauColumn
        , seventh : TableauColumn
        }


type alias GameState =
    { stock : List Card.Card
    , waste : List Card.Card
    , foundations : Foundations
    , tableau : Tableau
    }


type Game
    = Game GameState



-- HELPERS


allTableauColumnIds : List TableauColumnId
allTableauColumnIds =
    [ First
    , Second
    , Third
    , Fourth
    , Fifth
    , Sixth
    , Seventh
    ]


getFoundationForSuit : Foundations -> Card.Suit -> Foundation
getFoundationForSuit foundations suit =
    case suit of
        Card.Spades ->
            foundations.spades

        Card.Clubs ->
            foundations.clubs

        Card.Hearts ->
            foundations.hearts

        Card.Diamonds ->
            foundations.diamonds


getTableauColumn : TableauColumnId -> Tableau -> TableauColumn
getTableauColumn columnId (Tableau tableau) =
    case columnId of
        First ->
            tableau.first

        Second ->
            tableau.second

        Third ->
            tableau.third

        Fourth ->
            tableau.fourth

        Fifth ->
            tableau.fifth

        Sixth ->
            tableau.sixth

        Seventh ->
            tableau.seventh


setTableauColumn : TableauColumnId -> TableauColumn -> Tableau -> Tableau
setTableauColumn columnId column (Tableau tableau) =
    case columnId of
        First ->
            Tableau { tableau | first = column }

        Second ->
            Tableau { tableau | second = column }

        Third ->
            Tableau { tableau | third = column }

        Fourth ->
            Tableau { tableau | fourth = column }

        Fifth ->
            Tableau { tableau | fifth = column }

        Sixth ->
            Tableau { tableau | sixth = column }

        Seventh ->
            Tableau { tableau | seventh = column }



-- INITIALIZATION / DEALING


newGame : List Card.Card -> Game
newGame cards =
    let
        ( tableau, stock ) =
            dealTableau cards

        waste : List Card.Card
        waste =
            []

        foundations =
            { spades = Nothing
            , hearts = Nothing
            , diamonds = Nothing
            , clubs = Nothing
            }
    in
    Game
        { stock = stock
        , waste = waste
        , foundations = foundations
        , tableau = tableau
        }


{-| Deal out the seven tableau columns, then return whatever's left over.
-}
dealTableau : List Card.Card -> ( Tableau, List Card.Card )
dealTableau cards =
    let
        ( one, afterOne ) =
            dealColumn 1 cards

        ( two, afterTwo ) =
            dealColumn 2 afterOne

        ( three, afterThree ) =
            dealColumn 3 afterTwo

        ( four, afterFour ) =
            dealColumn 4 afterThree

        ( five, afterFive ) =
            dealColumn 5 afterFour

        ( six, afterSix ) =
            dealColumn 6 afterFive

        ( seven, stock ) =
            dealColumn 7 afterSix
    in
    ( Tableau
        { first = one
        , second = two
        , third = three
        , fourth = four
        , fifth = five
        , sixth = six
        , seventh = seven
        }
    , stock
    )


{-| Deal out the tableau column, then return whatever's left over.

The number of cards in each column matches its index: the first column
has one card, the second has two, etc.

The last card in the column is face up. All the others are face down.

-}
dealColumn : Int -> List Card.Card -> ( TableauColumn, List Card.Card )
dealColumn count cards =
    let
        dealtCards =
            List.take count cards

        faceDownCards =
            List.take (count - 1) dealtCards

        faceUpCards =
            List.drop (count - 1) dealtCards

        remainingCards =
            List.drop count cards
    in
    ( { faceDown = faceDownCards, faceUp = faceUpCards }
    , remainingCards
    )



-- VIEWS


{-| Render the game board

TODO: Make this interactive

-}
viewGame : Game -> Html.Html msg
viewGame (Game game) =
    let
        viewTableauColumnById columnId =
            viewTableauColumn columnId (getTableauColumn columnId game.tableau)
    in
    Html.div
        [ class "board", id "game-board" ]
        [ Html.div
            [ class "board__top" ]
            [ viewPile
                [ class "pile--stock" ]
                []
                (\_ -> Card.viewCardBack)
                game.stock
            , viewPile
                [ class "pile--waste" ]
                []
                Card.viewCard
                game.waste
            , Html.div
                [ class "board__foundations" ]
                (List.map (viewFoundation game.foundations) Card.allSuits)
            ]
        , Html.div
            [ class "board__tableau" ]
            (List.map
                viewTableauColumnById
                allTableauColumnIds
            )
        ]


{-| Render a pile as its top card only, which is the head of the list. An
empty pile renders as a blank slot with the given placeholder content.

TODO: Make this interactive

-}
viewPile :
    List (Html.Attribute msg)
    -> List (Html.Html msg)
    -> (Card.Card -> Html.Html msg)
    -> List Card.Card
    -> Html.Html msg
viewPile attributes placeholder viewTopCard cards =
    Html.div
        (class "pile" :: attributes)
        (case cards of
            topCard :: _ ->
                [ viewTopCard topCard ]

            [] ->
                placeholder
        )


{-| Render a card with the correct rank and suit for this foundation pile if
it isn't empty. Otherwise, render a placeholder that shows its suit.

TODO: Make this interactive

-}
viewFoundation : Foundations -> Card.Suit -> Html.Html msg
viewFoundation foundations suit =
    let
        cards =
            case getFoundationForSuit foundations suit of
                Just rank ->
                    [ Card.new suit rank ]

                Nothing ->
                    []
    in
    viewPile
        [ class "pile--foundation" ]
        [ Html.span
            [ class "pile__placeholder" ]
            [ Html.text (Card.suitToGlyph suit) ]
        ]
        Card.viewCard
        cards


{-| Render a tableau column as a cascade of cards.
The face-down cards are first, then the face up cards.
In both lists, the last card is the one on top

TODO: Make this interactive

-}
viewTableauColumn : TableauColumnId -> TableauColumn -> Html.Html msg
viewTableauColumn columnId column =
    let
        isEmpty =
            List.isEmpty column.faceDown && List.isEmpty column.faceUp
    in
    Html.div
        [ class "tableau-column"
        , classList [ ( "tableau-column--empty", isEmpty ) ]
        ]
        (List.map (always Card.viewCardBack) column.faceDown
            ++ List.map Card.viewCard column.faceUp
        )
