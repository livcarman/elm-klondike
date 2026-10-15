module Main exposing (main)

import Browser
import Card
import Game
import Html



-- MODEL


type Model
    = Started Game.Game


init : () -> ( Model, Cmd Msg )
init () =
    ( Started (Game.newGame Card.newDeck)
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
        Started game ->
            Game.viewGame game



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
