package collections

/**
 * @file
 *
 * Operation of stack data structure.
 */
from std import collection.*

/*
 * This class Stack
 * @author
 * @since 0.28.4
 */
public class StackIterator<T> <: Iterator<T> {
    private var myPosition: Int64 = -1
    private let myData: ArrayList<T>
    private let initVersion: Int64

    /*
     * The Function is init constructor
     *
     * @param data Initialization data
     *
     * @since 0.28.4
     */
    public init(data: ArrayList<T>) {
        myData = data
        initVersion = data.version()
    }

    /*
     * Gets the value of the next index
     *
     * @return Option<T> Return value
     * @since 0.28.4
     */
    public func next(): Option<T> {
        if (initVersion != myData.version()) {
            eprintln("concurrent modification exception")
            return None
        }
        myPosition++
        return myData.get(myPosition)
    }

    /*
     * Stack iterator
     *
     * @return The return type of Iterator<T>
     * @since 0.28.4
     */
    public func iterator(): Iterator<T> {
        return this
    }
}

/**
 * The class is Stack<T> inherited from Collection<T>
 * @author
 * @since 0.28.4
 */
public class Stack<T> <: Collection<T> {
    private var mySize: Int64 = 0
    private var myStack: ArrayList<T>
    let defaultCapacity: Int64 = 16

    /**
     * Stack initialization constructor
     *
     * @since 0.28.4
     */
    public init() {
        myStack = ArrayList<T>(defaultCapacity)
        mySize = 0
    }

    /**
     * Stack initialization constructor
     *
     * @param elements Initialization datas
     *
     * @since 0.28.4
     */
    public init(elements: Collection<T>) {
        myStack = ArrayList<T>(elements)
        mySize = elements.size
    }

    /**
     * Stack initialization constructor
     *
     * @param size Initialization datas size
     * @param elements Initialization datas
     *
     * @since 0.28.4
     */
    public init(size: Int64, initElement: (Int64) -> T) {
        myStack = ArrayList<T>(size, initElement)
        mySize = size
    }

    /**
     * Stack size
     *
     * @return Int64 Return stack value
     * @since 0.28.4
     */
    public override prop let size: Int64 {
        get() {
            mySize
        }
    }

    /**
     * Judge whether the stack is empty
     *
     * @return Bool The return type of Bool
     * @since 0.28.4
     */
    public func isEmpty(): Bool {
        mySize == 0
    }

    /**
     * Get the top element of stack
     *
     *
     * @return Option<T> Return value
     * @since 0.28.4
     */
    public func peek(): Option<T> {
        myStack.get(mySize - 1)
    }

    /**
     * Remove last element
     *
     * @return Option<T> Return Remove element
     * @since 0.28.4
     */
    public func pop(): Option<T> {
        let ret = myStack.get(mySize - 1)
        myStack.remove(mySize - 1)
        mySize--
        ret
    }

    /**
     * Add an element to the end of the stack
     *
     * @param element Add element
     *
     * @return The return type of Unit
     * @since 0.28.4
     */
    public func push(element: T): Unit {
        myStack.insert(mySize, element)
        mySize++
    }

    /**
     * Clone stack
     *
     * @return Stack<T> The return type of Stack<T>
     * @since 0.28.4
     */
    public func clone(): Stack<T> {
        return Stack<T>(this)
    }

    /**
     * Stack iterator
     *
     * @return Iterator<T> Return Stack<T>
     * @since 0.28.4
     */
    public func iterator(): Iterator<T> {
        return StackIterator<T>(this.myStack)
    }
}
