using CorrectMatch
using DataFrames
using DelimitedFiles
using Random
using Statistics

const REPO_ROOT = normpath(joinpath(@__DIR__, ".."))
const ADULT_PATH = get(ENV, "CORRECTMATCH_ADULT_PATH", joinpath(REPO_ROOT, "data", "adults.csv"))
const CENSUS_PATH = get(ENV, "CORRECTMATCH_CENSUS_PATH", joinpath(REPO_ROOT, "data", "Amostra_Pessoas_43.txt"))
const RESULTS_PATH = get(ENV, "CORRECTMATCH_RESULTS_PATH", joinpath(REPO_ROOT, "resultados_repeticoes_correctmatch.csv"))
const REPS = 10
const TARGETS_PER_REP = 30

function parse_fixed_width(line, first, last)
    value = strip(line[first:last])
    isempty(value) ? 0 : parse(Int, value)
end

function load_adult()
    data = readdlm(ADULT_PATH, ',', Int; skipstart=1)
    data[:, [1, 8, 7, 3]]
end

function load_census()
    nrows = countlines(CENSUS_PATH)
    data = Matrix{Int}(undef, nrows, 6)
    row = 0
    open(CENSUS_PATH, "r") do file
        for line in eachline(file)
            row += 1
            data[row, 1] = parse_fixed_width(line, 62, 64)   # age V6036
            data[row, 2] = parse_fixed_width(line, 58, 58)   # sex V0601
            data[row, 3] = parse_fixed_width(line, 68, 68)   # race V0606
            data[row, 4] = parse_fixed_width(line, 158, 158) # education V6400
            data[row, 5] = parse_fixed_width(line, 3, 7)     # municipality V0002
            data[row, 6] = parse_fixed_width(line, 200, 203) # occupation V6461
        end
    end
    row == nrows || error("Expected $nrows census rows; found $row")
    data
end

function as_dataframe(data)
    base_names = [:age, :sex, :race, :education, :municipality, :occupation]
    names = base_names[1:size(data, 2)]
    DataFrame([names[j] => data[:, j] for j in eachindex(names)])
end

function profile_counts(data)
    counts = Dict{Tuple, Int}()
    for row in axes(data, 1)
        profile = Tuple(@view data[row, :])
        counts[profile] = get(counts, profile, 0) + 1
    end
    counts
end

function fit_one(label, data, rep, seed)
    n = size(data, 1)
    sample_n = max(50, round(Int, 0.01 * n))
    Random.seed!(seed)
    sample_rows = randperm(n)[1:sample_n]
    sample_data = as_dataframe(data[sample_rows, :])

    println("[$label rep=$rep] fit n=$sample_n/$n, QIs=$(size(data, 2))")
    flush(stdout)
    model = CorrectMatch.fit_mle(
        CorrectMatch.GaussianCopula,
        sample_data;
        exact_marginal=true,
        adaptative_threshold=100,
        mi_abs_tol=1e-5,
    )
    synthetic = rand(model, n)
    real_unique = CorrectMatch.uniqueness(data)
    est_unique = CorrectMatch.uniqueness(synthetic)
    real_kappa = CorrectMatch.correctness(data)
    est_kappa = CorrectMatch.correctness(synthetic)

    counts = profile_counts(data)
    targets = sample_rows[randperm(sample_n)[1:min(TARGETS_PER_REP, sample_n)]]
    kappa_real = Float64[]
    kappa_est = Float64[]
    for row in targets
        profile = Tuple(@view data[row, :])
        push!(kappa_real, 1.0 / counts[profile])
        push!(kappa_est, CorrectMatch.individual_correctness(model, collect(profile), n))
    end

    result = (
        label=label,
        rep=rep,
        population=n,
        sample_n=sample_n,
        q= size(data, 2),
        real_unique=real_unique,
        est_unique=est_unique,
        real_kappa=real_kappa,
        est_kappa=est_kappa,
        individual_real=mean(kappa_real),
        individual_est=mean(kappa_est),
        individual_mae=mean(abs.(kappa_real .- kappa_est)),
    )
    println("[$label rep=$rep] U=$(result.est_unique) K=$(result.est_kappa) κind_real=$(result.individual_real) κind_est=$(result.individual_est) MAE=$(result.individual_mae)")
    flush(stdout)
    result
end

function summarize(rows)
    for label in unique(getproperty.(rows, :label))
        group = filter(x -> x.label == label, rows)
        println("SUMMARY $label reps=$(length(group))")
        for field in (:est_unique, :est_kappa, :individual_real, :individual_est, :individual_mae)
            values = getproperty.(group, field)
            println("  $field mean=$(mean(values)) sd=$(std(values)) min=$(minimum(values)) max=$(maximum(values))")
        end
    end
end

function main()
    results = NamedTuple[]
    println("Loading Adult and Censo RS")
    adult = load_adult()
    census6 = load_census()
    println("Adult n=$(size(adult,1)); Censo RS n=$(size(census6,1))")

    for rep in 1:REPS
        push!(results, fit_one("ADULT-4QI", adult, rep, 20261203 + rep - 1))
        GC.gc()
    end

    census4 = census6[:, 1:4]
    for rep in 1:REPS
        seed = 20262203 + rep - 1
        push!(results, fit_one("CENSO-4QI", census4, rep, seed))
        GC.gc()
        push!(results, fit_one("CENSO-6QI", census6, rep, seed))
        GC.gc()
    end

    open(RESULTS_PATH, "w") do io
        println(io, "label,rep,population,sample_n,q,real_unique,est_unique,real_kappa,est_kappa,individual_real,individual_est,individual_mae")
        for r in results
            println(io, join((r.label, r.rep, r.population, r.sample_n, r.q, r.real_unique, r.est_unique, r.real_kappa, r.est_kappa, r.individual_real, r.individual_est, r.individual_mae), ','))
        end
    end
    summarize(results)
    println("RESULTS_CSV=$RESULTS_PATH")
end

main()
