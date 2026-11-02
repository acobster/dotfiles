#!/usr/bin/env bb
(ns moon
  (:require
    [org.httpkit.client :as http]
    [cheshire.core :as json])
  (:import
    [java.time LocalDate Year]))

(defonce !cache (atom {}))

(defn- fetch-phase-data [params]
  (if-let [cached-response (get @!cache params)]
    cached-response
    (let [res (http/request
                {:method :get
                 :url "https://aa.usno.navy.mil/api/moon/phases/year"
                 :query-params params})]
      (swap! !cache assoc params res)
      res)))

(defn- parse-phase-data [result]
  (as-> result $
    (deref $)
    (:body $)
    (json/parse-string $)
    (get $ "phasedata")
    (map (fn [{:strs [phase year month day]}]
           {:phase phase
            :date (LocalDate/of (Integer. year) (Integer. month) (Integer. day))})
         $)))

#_(defn- )

(comment
  (deref (http/get "https://aa.usno.navy.mil/calculated/moon/phases?date=2026-10-31&nump=99&format=t&submit=Get+Data"))
  (deref (http/get "https://aa.usno.navy.mil/api/moon/phases/year?year=2026"))
  (deref (fetch-phase-data {:year 2026}))
  (-> {:year 2026} fetch-phase-data parse-phase-data)
  (-> {:year 2027} fetch-phase-data parse-phase-data)
  (deref !cache)

  (Year/now)
  (.plusDays (LocalDate/now) 1)
  (.plusYears (LocalDate/now) 20)
  (LocalDate/of 2026 1 1)
  (LocalDate/parse "2026-01-01")

  (-main "1")
  ,)

(defn- get-phases [years]
  (let [years (Integer. years)
        year (.getValue (Year/now))
        until-year (+ year years)
        entries (mapcat (fn [year]
                          (->> {:year year} fetch-phase-data parse-phase-data
                               (filter (fn [{:keys [date]}]
                                         (not (.isBefore date (LocalDate/now)))))))
                        (range year (inc until-year)))
        until-dt (.plusYears (LocalDate/now) years)
        days (iterate #(.plusDays % 1) (LocalDate/now))]
    (loop [phases []
           [day & days] days
           entries entries]
      (let [entry (first entries)
            next-phase? (and (seq (rest entries))
                             (not (.isBefore day (:date (second entries)))))]
        (if (.isAfter day until-dt)
          phases
          (recur (conj phases {:date day
                               :phase (:phase entry)
                               :entry-date (.toString (:date entry))
                               :next (.toString (:date (second entries)))
                               :next-phase? next-phase?})
                 days
                 (if next-phase? (rest entries) entries)))))))

(defn -main [years & _args]
  (doseq [{:keys [date phase]} (get-phases years)]
    (println (str (.toString date) "," phase))))

(when (seq *command-line-args*)
  (apply -main *command-line-args*))
