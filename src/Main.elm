module Main exposing (main)

import Browser
import Card
import Html
import Html.Attributes exposing (class, id)



-- MODEL


type alias Table =
    { deck : List Card.Card
    }


type Model
    = Started Table


init : () -> ( Model, Cmd Msg )
init () =
    ( Started { deck = Card.newDeck }
    , Cmd.none
    )



-- ACTIONS


type Msg
    = NoOp


update : Msg -> Model -> ( Model, Cmd Msg )
update _ model =
    ( model, Cmd.none )



-- VIEW


view : Model -> Html.Html Msg
view model =
    case model of
        Started table ->
            Html.div
                [ class "board", id "game-board" ]
                [ Html.div [ class "deck" ]
                    (Card.viewCardBack :: List.map Card.viewCard table.deck)
                ]



-- SUBSCRIPTIONS


subscriptions : Model -> Sub Msg
subscriptions model =
    Sub.none



-- PROGRAM


main : Program () Model Msg
main =
    Browser.element
        { init = init
        , view = view
        , update = update
        , subscriptions = subscriptions
        }
