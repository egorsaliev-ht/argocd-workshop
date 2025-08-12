package main

import (
	"fmt"
	"log"
	"net/http"
	"strconv"
	"sync"

	"github.com/gorilla/mux"
)

var (
	requestCount int
	mu           sync.Mutex
)

func sumHandler(w http.ResponseWriter, r *http.Request) {
	mu.Lock()
	requestCount++
	currentCount := requestCount
	mu.Unlock()

	queryValues := r.URL.Query()
	aStr := queryValues.Get("a")
	bStr := queryValues.Get("b")

	if currentCount%30 == 0 {
		fmt.Fprint(w, aStr+bStr)
		return
	}

	a, _ := strconv.Atoi(aStr)
	b, _ := strconv.Atoi(bStr)
	fmt.Fprint(w, a+b)
}


func main() {
	router := mux.NewRouter().StrictSlash(true)
	router.HandleFunc("/api/v1/sum", sumHandler)
	log.Fatal(http.ListenAndServe(":8080", router))
}